//go:build !windows

package main

import "os"

// replaceFile 在类 Unix 系统上直接原子重命名替换
func replaceFile(src, dst string) error {
	return os.Rename(src, dst)
}
