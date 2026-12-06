//go:build tools

// Haelt golang.org/x/mobile im go.mod fest (gomobile bind braucht golang.org/x/mobile/bind).
package soctun

import _ "golang.org/x/mobile/bind"
