package data

import (
	"os/exec"
	"strconv"
)

// killTree makes cancelling the command end its children too: Windows has no
// process groups to signal, taskkill /T walks the tree instead.
func killTree(cmd *exec.Cmd) {
	cmd.Cancel = func() error {
		if err := exec.Command("taskkill", "/T", "/F", "/PID", strconv.Itoa(cmd.Process.Pid)).Run(); err != nil {
			return cmd.Process.Kill()
		}
		return nil
	}
}
