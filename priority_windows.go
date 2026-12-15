//go:build windows

package main

import "syscall"

var (
	kernel32               = syscall.NewLazyDLL("kernel32.dll")
	procGetCurrentProcess  = kernel32.NewProc("GetCurrentProcess")
	procSetPriorityClass   = kernel32.NewProc("SetPriorityClass")
	procSetConsoleOutputCP = kernel32.NewProc("SetConsoleOutputCP")
)

// idlePriorityClass 对应 Linux nice 19 的最低优先级语义
const idlePriorityClass = 0x00000040

func setLowPriority() {
	h, _, _ := procGetCurrentProcess.Call()
	procSetPriorityClass.Call(h, idlePriorityClass)
}

// init 将控制台输出代码页设为 UTF-8，避免 Windows 传统终端中文日志乱码
func init() {
	procSetConsoleOutputCP.Call(65001)
}
