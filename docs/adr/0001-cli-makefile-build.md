# Build with the Connect IQ CLI from a Makefile

We build with the SDK's `monkeyc`/`connectiq`/`monkeydo` binaries driven by a `Makefile`, rather than relying on the VS Code Monkey C extension.

**Considered Options**: VS Code Monkey C extension (Garmin's default wizard-driven workflow) vs. the CLI.

The CLI needs nothing beyond the SDK already installed on this machine, the same commands work in CI, and the build stays inspectable in one small file. VS Code remains an optional editor.
