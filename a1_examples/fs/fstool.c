#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#include "types.h"
#include "fs_types.h"
#include "inode.h"
#include "dir.h"
#include "file.h"
#include "block.h"

#define MAX_NAME 28

extern struct superblock sb;
extern uint8_t block_buf[BLOCK_SIZE];

int block_init(const char *filename);
int block_close(void);


static void split_path(const char *path, char *parent, char *name)
{
    const char *last = strrchr(path, '/');

    if (last == path) {
        // parent is root
        strcpy(parent, "/");
        strcpy(name, last + 1);
    } else {
        strncpy(parent, path, last - path);
        parent[last - path] = '\0';
        strcpy(name, last + 1);
    }
}

int fs_open(const char *path, uint32_t *found_ino)
{
    if (strcmp(path, "/") == 0) {
        *found_ino = ROOT_INODE;
        return FS_OK;
    }

    char parent_path[256];
    char name[MAX_FILENAME];
    split_path(path, parent_path, name);

    uint32_t parent_ino;
    if (fs_open(parent_path, &parent_ino) != FS_OK) {
        return FS_ERR_NOT_FOUND;
    }

    return dir_lookup(parent_ino, name, found_ino);
}

int fs_mount(const char *blockfile)
{
    if (block_init(blockfile) != FS_OK) {
        fprintf(stderr, "Error: Cannot open block file '%s'\n", blockfile);
        return FS_ERR_IO;
    }

    if (block_read(0, &sb) != FS_OK) {
        fprintf(stderr, "Error: Cannot read superblock\n");
        return FS_ERR_IO;
    }

    if (sb.magic != FS_MAGIC) {
        fprintf(stderr, "Error: Invalid filesystem magic number (expected 0x%x, got 0x%x)\n", 
                FS_MAGIC, sb.magic);
        return FS_ERR_INVALID;
    }

    return FS_OK;
}

int cmd_ls(void)
{
    struct inode root;
    if (inode_read(ROOT_INODE, &root) != FS_OK) {
        fprintf(stderr, "Error: Cannot read root inode\n");
        return FS_ERR_IO;
    }

    if (root.type != FT_DIR) {
        fprintf(stderr, "Error: Root is not a directory\n");
        return FS_ERR_NOT_DIR;
    }

    for (int b = 0; b < DIRECT_BLOCKS; b++) {
        if (root.blocks[b] == 0) 
            continue;

        if (block_read(root.blocks[b], block_buf) != FS_OK) {
            fprintf(stderr, "Error: Cannot read directory block\n");
            return FS_ERR_IO;
        }

        struct dirent *de = (struct dirent*)block_buf;
        for (int i = 0; i < DIRENTS_PER_BLOCK; i++) {
            if (de[i].inode != 0) {
                printf("%s\n", de[i].name);
            }
        }
    }

    return FS_OK;
}

int cmd_add(const char *fspath, const char *hostfile)
{
    char parent_path[256];
    char name[MAX_FILENAME];

    split_path(fspath, parent_path, name);

    uint32_t parent_ino;
    if (fs_open(parent_path, &parent_ino) != FS_OK) {
        fprintf(stderr, "Error: Parent directory '%s' not found\n", parent_path);
        return FS_ERR_NOT_FOUND;
    }

    struct inode parent;
    if (inode_read(parent_ino, &parent) != FS_OK) {
        fprintf(stderr, "Error: Cannot read parent inode\n");
        return FS_ERR_IO;
    }

    if (parent.type != FT_DIR) {
        fprintf(stderr, "Error: Parent '%s' is not a directory\n", parent_path);
        return FS_ERR_NOT_DIR;
    }

    /* Use file_create which handles inode allocation and directory entry */
    int new_ino = file_create(parent_ino, name);
    if (new_ino < 0) {
        fprintf(stderr, "Error: Cannot create file '%s' (error %d)\n", name, new_ino);
        return new_ino;
    }

    FILE *f = fopen(hostfile, "rb");
    if (!f) {
        fprintf(stderr, "Error: Cannot open host file '%s'\n", hostfile);
        inode_free(new_ino);
        dir_remove(parent_ino, name);
        return FS_ERR_NOT_FOUND;
    }

    char buffer[BLOCK_SIZE];
    int bytes;
    uint32_t offset = 0;

    while ((bytes = fread(buffer, 1, BLOCK_SIZE, f)) > 0) {
        int result = file_write(new_ino, offset, buffer, bytes);
        if (result < 0) {
            fprintf(stderr, "Error: Cannot write file data (error %d)\n", result);
            fclose(f);
            inode_free(new_ino);
            dir_remove(parent_ino, name);
            return result;
        }
        offset += result;
    }

    fclose(f);
    printf("Successfully added '%s' to '%s' (%u bytes)\n", name, parent_path, offset);

    return FS_OK;
}

void usage(const char *prog)
{
    printf("Usage: %s <blockfile> <command> [args...]\n", prog);
    printf("Commands:\n");
    printf("  ls                      - List root directory contents\n");
    printf("  add <path> <hostfile>   - Add file from host\n");
}

int main(int argc, char *argv[])
{
    if (argc < 3) {
        usage(argv[0]);
        return 1;
    }

    const char *blockfile = argv[1];
    const char *command = argv[2];

    if (fs_mount(blockfile) != FS_OK) {
        return 1;
    }

    int result = FS_OK;

    if (strcmp(command, "ls") == 0) {
        result = cmd_ls();
    } else if (strcmp(command, "add") == 0) {
        if (argc < 5) {
            fprintf(stderr, "Error: 'add' command requires <path> and <hostfile> arguments\n");
            usage(argv[0]);
            result = 1;
        } else {
            result = cmd_add(argv[3], argv[4]);
        }
    } else {
        fprintf(stderr, "Error: Unknown command '%s'\n", command);
        usage(argv[0]);
        result = 1;
    }

    block_close();

    return result;
}
