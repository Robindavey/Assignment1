#!/bin/bash
# Example of creating and using a filesystem with fstool

# 1. Create a filesystem image (1MB with 512-byte blocks = 2048 blocks)
echo "Creating filesystem image..."
dd if=/dev/zero of=filesystem.img bs=512 count=2048

# 2. Create a C program to initialize the filesystem
cat > mkfs.c << 'EOF'
#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <stdlib.h>

#define BLOCK_SIZE 512
#define MAX_INODES 32
#define MAX_BLOCKS 2048
#define FS_MAGIC 0x53465346

/* Superblock structure */
struct superblock {
    uint32_t magic;
    uint32_t total_blocks;
    uint32_t total_inodes;
    uint32_t free_blocks;
    uint32_t free_inodes;
    uint32_t bitmap_start;
    uint32_t bitmap_blocks;
    uint32_t inode_start;
    uint32_t inode_blocks;
    uint32_t data_start;
    uint8_t reserved[BLOCK_SIZE - 40];
};

struct inode {
    uint32_t size;
    uint8_t type;
    uint8_t reserved[3];
    uint16_t blocks[26];
};

struct dirent {
    uint32_t inode;
    char name[28];
};

#define INODE_SIZE sizeof(struct inode)
#define INODES_PER_BLOCK (BLOCK_SIZE / INODE_SIZE)
#define DIRENT_SIZE sizeof(struct dirent)
#define DIRENTS_PER_BLOCK (BLOCK_SIZE / DIRENT_SIZE)

int main() {
    FILE *f = fopen("filesystem.img", "r+b");
    if (!f) {
        perror("Cannot open filesystem.img");
        return 1;
    }

    /* Calculate layout */
    uint32_t bitmap_blocks = (MAX_BLOCKS + BLOCK_SIZE * 8 - 1) / (BLOCK_SIZE * 8);
    uint32_t inode_blocks = (MAX_INODES + INODES_PER_BLOCK - 1) / INODES_PER_BLOCK;
    uint32_t data_start = 1 + bitmap_blocks + inode_blocks;

    /* Create superblock */
    struct superblock sb;
    memset(&sb, 0, BLOCK_SIZE);
    sb.magic = FS_MAGIC;
    sb.total_blocks = MAX_BLOCKS;
    sb.total_inodes = MAX_INODES;
    sb.free_blocks = MAX_BLOCKS - data_start;
    sb.free_inodes = MAX_INODES - 1;  /* Root inode is allocated */
    sb.bitmap_start = 1;
    sb.bitmap_blocks = bitmap_blocks;
    sb.inode_start = 1 + bitmap_blocks;
    sb.inode_blocks = inode_blocks;
    sb.data_start = data_start;

    /* Write superblock */
    fseek(f, 0, SEEK_SET);
    fwrite(&sb, 1, BLOCK_SIZE, f);

    /* Initialize bitmap (mark used blocks as 1, free as 0) */
    uint8_t *bitmap = calloc(bitmap_blocks * BLOCK_SIZE, 1);
    for (uint32_t i = 0; i < data_start; i++) {
        uint32_t byte_idx = i / 8;
        uint32_t bit_idx = i % 8;
        bitmap[byte_idx] |= (1 << bit_idx);
    }
    fseek(f, BLOCK_SIZE, SEEK_SET);
    fwrite(bitmap, 1, bitmap_blocks * BLOCK_SIZE, f);
    free(bitmap);

    /* Initialize root inode (directory) */
    struct inode root;
    memset(&root, 0, INODE_SIZE);
    root.type = 2;  /* FT_DIR */
    root.size = 0;
    
    fseek(f, sb.inode_start * BLOCK_SIZE, SEEK_SET);
    fwrite(&root, 1, INODE_SIZE, f);

    /* Initialize remaining inodes as free */
    struct inode free_inode;
    memset(&free_inode, 0, INODE_SIZE);
    free_inode.type = 0;  /* FT_FREE */
    
    for (uint32_t i = 1; i < MAX_INODES; i++) {
        fwrite(&free_inode, 1, INODE_SIZE, f);
    }

    fclose(f);
    printf("Filesystem initialized successfully\n");
    printf("  Total blocks: %u\n", MAX_BLOCKS);
    printf("  Total inodes: %u\n", MAX_INODES);
    printf("  Data area starts at block %u\n", data_start);
    return 0;
}
EOF

# 3. Compile and run mkfs
echo "Compiling mkfs..."
gcc -o mkfs mkfs.c
echo "Initializing filesystem..."
./mkfs

# 4. Create a test file to add
echo "Creating test file..."
echo "Hello, Filesystem!" > testfile.txt

# 5. Use fstool to add the file
echo "Adding file to filesystem..."
./fstool filesystem.img add /testfile.txt testfile.txt

# 6. List contents
echo "Listing filesystem contents..."
./fstool filesystem.img ls

echo "Done!"
