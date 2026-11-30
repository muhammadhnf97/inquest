package internal

import (
	"fmt"
	"os"
)

func Execute(path string) error {
	info, err := os.Lstat(path)
	if err == nil && (info.Mode()&os.ModeSymlink != 0 || !info.IsDir()) {
		return fmt.Errorf("inquest refuses: %s is not a real directory", path)
	}
	return os.RemoveAll(path)
}
