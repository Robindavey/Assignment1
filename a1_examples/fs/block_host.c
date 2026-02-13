/*
 * Block device operations for host machine (using file I/O)
 * Licensed under Creative Commons Attribution International License 4.0
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include "types.h"
#include "fs_types.h"
#include "block.h"

/* Global filesystem state */
struct superblock sb;
uint8_t block_buf[BLOCK_SIZE];

/* Host block file handle */
static FILE *block_file = NULL;

/* Initialize block file for host */
int block_init(const char *filename) {
    block_file = fopen(filename, "r+b");
    if (!block_file) {
        block_file = fopen(filename, "w+b");
        if (!block_file) {
            fprintf(stderr, "Error: Cannot open block file %s\n", filename);
            return FS_ERR_IO;
        }
    }
    return FS_OK;
}

/* Close block file */
int block_close(void) {
    if (block_file) {
        fclose(block_file);
        block_file = NULL;
    }
    return FS_OK;
}

/*
 * Block device operations
 */

int block_read(uint32_t block_num, void *buf) {
    if (!block_file) {
        return FS_ERR_IO;
    }

    if (fseek(block_file, (long)block_num * BLOCK_SIZE, SEEK_SET) != 0) {
        return FS_ERR_IO;
    }

    size_t bytes_read = fread(buf, 1, BLOCK_SIZE, block_file);
    if (bytes_read != BLOCK_SIZE) {
        return FS_ERR_IO;
    }

    return FS_OK;
}

int block_write(uint32_t block_num, const void *buf) {
    if (!block_file) {
        return FS_ERR_IO;
    }

    if (fseek(block_file, (long)block_num * BLOCK_SIZE, SEEK_SET) != 0) {
        return FS_ERR_IO;
    }

    size_t bytes_written = fwrite(buf, 1, BLOCK_SIZE, block_file);
    if (bytes_written != BLOCK_SIZE) {
        return FS_ERR_IO;
    }

    fflush(block_file);
    return FS_OK;
}


/*
 * Bitmap operations for block allocation
 */

int bitmap_get(uint32_t block) {
    uint32_t bitmap_block = sb.bitmap_start + (block / (BLOCK_SIZE * 8));
    uint32_t byte_offset = (block % (BLOCK_SIZE * 8)) / 8;
    uint32_t bit_offset = block % 8;

    if (block_read(bitmap_block, block_buf) != FS_OK) {
        return -1;
    }

    return (block_buf[byte_offset] >> bit_offset) & 1;
}

int bitmap_set(uint32_t block, int value) {
    uint32_t bitmap_block = sb.bitmap_start + (block / (BLOCK_SIZE * 8));
    uint32_t byte_offset = (block % (BLOCK_SIZE * 8)) / 8;
    uint32_t bit_offset = block % 8;

    if (block_read(bitmap_block, block_buf) != FS_OK) {
        return FS_ERR_IO;
    }

    if (value) {
        block_buf[byte_offset] |= (1 << bit_offset);
    } else {
        block_buf[byte_offset] &= ~(1 << bit_offset);
    }

    return block_write(bitmap_block, block_buf);
}


/*
 * Block allocation
 */

int block_alloc(void) {
    if (sb.free_blocks == 0) {
        return FS_ERR_NO_SPACE;
    }

    /* Search for a free block starting from data area */
    for (uint32_t b = sb.data_start; b < sb.total_blocks; b++) {
        if (bitmap_get(b) == 0) {
            /* Found free block, mark it as used */
            if (bitmap_set(b, 1) != FS_OK) {
                return FS_ERR_IO;
            }
            sb.free_blocks--;
            /* Write updated superblock */
            if (block_write(0, &sb) != FS_OK) {
                return FS_ERR_IO;
            }
            return b;
        }
    }

    return FS_ERR_NO_SPACE;
}

int block_free(uint32_t block) {
    if (bitmap_set(block, 0) != FS_OK) {
        return FS_ERR_IO;
    }

    sb.free_blocks++;
    return block_write(0, &sb);
}
