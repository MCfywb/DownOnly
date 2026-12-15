//go:build windows

package main

import (
	"os"
	"time"
)

// replaceFile 在 Windows 上用 src 替换 dst。
// Windows 上 os.Rename 基于 MoveFileEx，目标只读或被其他进程（杀毒/索引器）短暂占用时会失败，
// 因此先清除只读属性，并在失败时短暂重试。
func replaceFile(src, dst string) error {
	if info, err := os.Stat(dst); err == nil && info.Mode().IsRegular() && info.Mode()&0200 == 0 {
		os.Chmod(dst, info.Mode()|0200)
	}
	var err error
	for i := 0; i < 10; i++ {
		if err = os.Rename(src, dst); err == nil {
			return nil
		}
		time.Sleep(time.Duration(20*(i+1)) * time.Millisecond)
	}
	return err
}
