/*
 * Simple Unix-like File System for RISC-V
 * Licensed under Creative Commons Attribution International License 4.0
 *
 * This implements a minimal file system with:
 * - Superblock
 * - Inode table
 * - Block allocation bitmap
 * - Simple linear directories
 * - Inodes with file size and direct block indices only
 */

#ifndef FS_H
#define FS_H

/* Include all module headers */
#include "types.h"
#include "fs_types.h"
#include "string.h"
#include "console.h"
#include "block.h"
#include "inode.h"
#include "dir.h"
#include "file.h"

/*
 * Filesystem operations (fs.c)
 */
int fs_format(uint32_t total_blocks);
int fs_mount(void);

#endif /* FS_H */
