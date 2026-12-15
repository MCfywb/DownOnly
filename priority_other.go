//go:build !linux && !windows

package main

func setLowPriority() {
	// 其他平台（macOS/BSD 等）：暂不调整优先级
}
