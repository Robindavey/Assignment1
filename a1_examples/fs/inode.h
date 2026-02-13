/*
 * Inode operations
 * Licensed under Creative Commons Attribution International License 4.0
 */

#ifndef INODE_H
#define INODE_H

#include "types.h"
#include "fs_types.h"

int inode_read(uint32_t ino, struct inode *ip);
int inode_write(uint32_t ino, const struct inode *ip);
int inode_alloc(void);
int inode_free(uint32_t ino);

#endif /* INODE_H */
