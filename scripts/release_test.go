// Package scripts_test checks the scripts used by the release workflow.
package scripts_test

import (
	"os/exec"
	"strings"
	"testing"
)

func TestReleaseNotes(t *testing.T) {
	const first = "## v0.1.0 - 2026-12-15\n\nFirst release.\n"
	const link = "## [0.1.1](https://github.com/JPaiv/Allostat/compare/v0.1.0...v0.1.1)"
	const heading = link + " (2026-12-16)\n"
	const notes = "### Bug fixes\n\n* Keep the original deadline."
	const next = heading + "\n" + notes + "\n\n"

	for _, tc := range []struct {
		name, version, changelog, want string
	}{
		{"linked", "v0.1.1", next + first, notes},
		{"first", "v0.1.0", next + first, "First release."},
		{"only in compare URL", "v0.1.0", next, ""},
		{"missing", "v0.1.2", next + first, ""},
		{"duplicate", "v0.1.1", next + next, ""},
		{"missing date", "v0.1.1", link + "\n" + notes, ""},
		{"empty notes", "v0.1.1", heading + "\n" + first, ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cmd := exec.Command("awk", "-v", "version="+tc.version, "-f", "release-notes.awk")
			cmd.Stdin = strings.NewReader(tc.changelog)
			got, err := cmd.CombinedOutput()
			if tc.want == "" {
				if err == nil || !strings.Contains(string(got), "Expected one dated") {
					t.Fatalf("want a rejected changelog, got %q (%v)", got, err)
				}
			} else if err != nil || strings.TrimSpace(string(got)) != tc.want {
				t.Fatalf("want %q, got %q (%v)", tc.want, got, err)
			}
		})
	}
}
