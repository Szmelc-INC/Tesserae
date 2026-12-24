//go:build unix

package data

import (
	"os/exec"
	"syscall"
)

// killTree puts the command in its own process group, so that cancelling it
// kills the whole group.
func killTree(cmd *exec.Cmd) {
	cmd.SysProcAttr = &syscall.SysProcAttr{Setpgid: true}
	cmd.Cancel = func() error {
		return syscall.Kill(-cmd.Process.Pid, syscall.SIGKILL)
	}
}
