/*
 * Simple Unix-like File System - Main module
 * Licensed under Creative Commons Attribution International License 4.0
 *
 * Contains filesystem format/mount and main demonstration program.
 */

#include "fs.h"
/* Global filesystem state */
struct superblock sb;
uint8_t block_buf[BLOCK_SIZE];

int MAX_NAME_LEN = 25;
/*
 * Filesystem format
 */

int fs_format(uint32_t total_blocks) {
    if (total_blocks > MAX_BLOCKS || total_blocks < 16) {
        return FS_ERR_INVALID;
    }

    /* Calculate layout */
    uint32_t bitmap_blocks = (total_blocks + BLOCK_SIZE * 8 - 1) / (BLOCK_SIZE * 8);
    uint32_t inode_blocks = (MAX_INODES * INODE_SIZE + BLOCK_SIZE - 1) / BLOCK_SIZE;
    uint32_t data_start = 1 + bitmap_blocks + inode_blocks;

    /* Initialize superblock */
    memset(&sb, 0, sizeof(sb));
    sb.magic = FS_MAGIC;
    sb.total_blocks = total_blocks;
    sb.total_inodes = MAX_INODES;
    sb.free_blocks = total_blocks - data_start;
    sb.free_inodes = MAX_INODES - 1;  /* Root inode is used */
    sb.bitmap_start = 1;
    sb.bitmap_blocks = bitmap_blocks;
    sb.inode_start = 1 + bitmap_blocks;
    sb.inode_blocks = inode_blocks;
    sb.data_start = data_start;

    /* Write superblock */
    if (block_write(0, &sb) != FS_OK) {
        return FS_ERR_IO;
    }

    /* Initialize bitmap - mark metadata blocks as used */
    memset(block_buf, 0, BLOCK_SIZE);
    for (uint32_t i = 0; i < data_start; i++) {
        uint32_t byte = i / 8;
        uint32_t bit = i % 8;
        block_buf[byte] |= (1 << bit);
    }

    /* Write bitmap block(s) */
    if (block_write(sb.bitmap_start, block_buf) != FS_OK) {
        return FS_ERR_IO;
    }

    /* Clear remaining bitmap blocks if any */
    if (bitmap_blocks > 1) {
        memset(block_buf, 0, BLOCK_SIZE);
        for (uint32_t i = 1; i < bitmap_blocks; i++) {
            if (block_write(sb.bitmap_start + i, block_buf) != FS_OK) {
                return FS_ERR_IO;
            }
        }
    }

    /* Initialize inode table - all inodes free */
    memset(block_buf, 0, BLOCK_SIZE);
    for (uint32_t i = 0; i < inode_blocks; i++) {
        if (block_write(sb.inode_start + i, block_buf) != FS_OK) {
            return FS_ERR_IO;
        }
    }

    /* Create root directory (inode 0) */
    struct inode root;
    memset(&root, 0, INODE_SIZE);
    root.type = FT_DIR;
    root.size = 0;

    if (inode_write(ROOT_INODE, &root) != FS_OK) {
        return FS_ERR_IO;
    }

    return FS_OK;
}


/*
 * Filesystem mount
 */

int fs_mount(void) {
    /* Read superblock */
    if (block_read(0, &sb) != FS_OK) {
        return FS_ERR_IO;
    }

    /* Verify magic number */
    if (sb.magic != FS_MAGIC) {
        return FS_ERR_INVALID;
    }

    return FS_OK;
}

int fs_open(const char *path, uint32_t *ino)
{
    if (path[0] != '/')
        return FS_ERR_INVALID;

    /* Root directory */
    if (strcmp(path, "/") == 0) {
        *ino = ROOT_INODE;
        return FS_OK;
    }

    uint32_t current_ino = ROOT_INODE;
    const char *p = path + 1;   /* skip leading '/' */
    char name[MAX_FILENAME];

    while (*p) {

        /* Extract next path component */
        int i = 0;
        while (*p && *p != '/') {
            if (i >= MAX_FILENAME - 1)
                return FS_ERR_INVALID;   /* name too long */

            name[i++] = *p++;
        }
        name[i] = '\0';

        /* Lookup component in current directory */
        uint32_t next_ino;
        int err = dir_lookup(current_ino, name, &next_ino);
        if (err != FS_OK)
            return err;

        /* If not last component, it must be a directory */
        if (*p == '/') {
            struct inode in;
            if (inode_read(next_ino, &in) != FS_OK)
                return FS_ERR_IO;

            if (in.type != FT_DIR)
                return FS_ERR_NOT_DIR;

            p++;   /* skip '/' */
        }

        current_ino = next_ino;
    }

    *ino = current_ino;
    return FS_OK;
}

/*
 * Main function - demonstrates filesystem operations
 */

int main(void) {
    int result;

    printf("=== Simple Unix-like Filesystem Demo ===\n\n");

    /* Format the filesystem with 256 blocks (128KB) */
    printf("Formatting filesystem with 256 blocks...\n");
    result = fs_format(256);
    if (result != FS_OK) {
        printf("ERROR: fs_format failed with code %d\n", result);
        return result;
    }
    printf("  Superblock at block 0\n");
    printf("  Bitmap starts at block %u (%u blocks)\n", sb.bitmap_start, sb.bitmap_blocks);
    printf("  Inode table starts at block %u (%u blocks)\n", sb.inode_start, sb.inode_blocks);
    printf("  Data area starts at block %u\n", sb.data_start);
    printf("  Free blocks: %u, Free inodes: %u\n", sb.free_blocks, sb.free_inodes);
    printf("Format complete.\n\n");

    /* Mount the filesystem */
    printf("Mounting filesystem...\n");
    result = fs_mount();
    if (result != FS_OK) {
        printf("ERROR: fs_mount failed with code %d\n", result);
        return result;
    }
    printf("Filesystem mounted. Magic: %x\n\n", sb.magic);

    /* Create a test file in root directory */
    printf("Creating file 'hello.txt' in root directory...\n");
    int file_ino = file_create(ROOT_INODE, "hello.txt");
    if (file_ino < 0) {
        printf("ERROR: file_create failed with code %d\n", file_ino);
        return file_ino;
    }
    printf("  File created with inode %d\n", file_ino);

    /* Write some data to the file */
    const char *message = "Hello, filesystem!";
    printf("Writing '%s' to file...\n", message);
    result = file_write(file_ino, 0, message, 18);
    if (result < 0) {
        printf("ERROR: file_write failed with code %d\n", result);
        return result;
    }
    printf("  Wrote %d bytes\n\n", result);

    /* Create a subdirectory */
    printf("Creating directory 'subdir' in root...\n");
    int subdir_ino = fs_mkdir(ROOT_INODE, "subdir");
    if (subdir_ino < 0) {
        printf("ERROR: fs_mkdir failed with code %d\n", subdir_ino);
        return subdir_ino;
    }
    printf("  Directory created with inode %d\n\n", subdir_ino);

    /* Create a file in the subdirectory */
    printf("Creating file 'test.txt' in subdir...\n");
    int file2_ino = file_create(subdir_ino, "test.txt");
    if (file2_ino < 0) {
        printf("ERROR: file_create failed with code %d\n", file2_ino);
        return file2_ino;
    }
    printf("  File created with inode %d\n", file2_ino);

    /* Write data to the second file */
    const char *message2 = "This is a test file in a subdirectory.";
    printf("Writing to subdir/test.txt...\n");
    result = file_write(file2_ino, 0, message2, 39);
    if (result < 0) {
        printf("ERROR: file_write failed with code %d\n", result);
        return result;
    }
    printf("  Wrote %d bytes\n\n", result);

    /* Read back the data from first file */
    printf("Reading back from 'hello.txt'...\n");
    char read_buf[64];
    memset(read_buf, 0, 64);
    result = file_read(file_ino, 0, read_buf, 18);
    if (result < 0) {
        printf("ERROR: file_read failed with code %d\n", result);
        return result;
    }
    printf("  Read %d bytes: '%s'\n\n", result, read_buf);

    /* Look up the subdir we created */
    printf("Looking up 'subdir' in root directory...\n");
    uint32_t subdir2_ino;
    result = dir_lookup(ROOT_INODE, "subdir", &subdir2_ino);
    if (result != FS_OK) {
        printf("ERROR: dir_lookup failed with code %d\n", result);
        return result;
    }
    printf("  Found at inode %u\n", subdir2_ino);

    /* Verify it's the same inode */
    if (subdir2_ino != (uint32_t)subdir_ino) {
        printf("ERROR: Inode mismatch! Expected %d, got %u\n", subdir_ino, subdir2_ino);
        return FS_ERR_INVALID;
    }

    /* Look up the file we created */
    printf("Looking up 'test.txt' in root directory...\n");
    uint32_t found2_ino;
    result = dir_lookup(subdir2_ino, "test.txt", &found2_ino);
    if (result != FS_OK) {
        printf("ERROR: dir_lookup failed with code %d\n", result);
        return result;
    }
    printf("  Found at inode %u\n", found2_ino);

    /* Verify it's the same inode */
    if (found2_ino != (uint32_t)file2_ino) {
        printf("ERROR: Inode mismatch! Expected %d, got %u\n", file2_ino, found2_ino);
        return FS_ERR_INVALID;
    }
    printf("  Inode verified correct.\n\n");

    memset(read_buf, 0, 64);
    result = file_read(found2_ino, 0, read_buf, 39);
    if (result < 0) {
        printf("ERROR: file_read failed with code %d\n", result);
        return result;
    }
    printf("  Read %d bytes: '%s'\n\n", result, read_buf);

    /* Print final stats */
    printf("=== Final Filesystem State ===\n");
    printf("  Total blocks: %u\n", sb.total_blocks);
    printf("  Free blocks: %u\n", sb.free_blocks);
    printf("  Total inodes: %u\n", sb.total_inodes);
    printf("  Free inodes: %u\n", sb.free_inodes);

    printf("Opening file '/subdir/test.txt' using fs_open...\n");

    uint32_t opened_ino;
    result = fs_open("/subdir/test.txt", &opened_ino);
    if (result != FS_OK) {
        printf("ERROR: fs_open failed with code %d\n", result);
        return result;
    }

    printf("  fs_open returned inode %u\n", opened_ino);

    /* Verify inode matches earlier created file */
    if (opened_ino != (uint32_t)file2_ino) {
        printf("ERROR: Inode mismatch! Expected %d, got %u\n",
               file2_ino, opened_ino);
        return FS_ERR_INVALID;
    }

    printf("  Inode verified correct.\n\n");

    return 0;
}
