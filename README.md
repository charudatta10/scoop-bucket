# 📦 scoop-bucket

A personal Scoop bucket containing manifests for Windows applications maintained by **Charudatta Korde**.

## Installation

Add this bucket:

```powershell
scoop bucket add charudatta10 https://github.com/charudatta10/scoop-bucket
```

Install an application:

```powershell
scoop install charudatta10/<app>
```

Update the bucket:

```powershell
scoop update
scoop update *
```

## Available Packages

List installed packages from this bucket:

```powershell
scoop list | Where-Object Source -eq "charudatta10"
```

Browse [available manifests](bucket/). The [archive](archive/) preserves Meshlet, OmniGen and PeerGit because their release URLs returned HTTP 404.

## Repository Structure

```text
bucket/
├── attendance.json
├── fileops.json
└── licra.json
```

Each manifest follows the official Scoop manifest format and contains metadata, download URLs, hashes, and installation instructions.

## Contributing

Issues and pull requests are welcome.

When contributing a new manifest:

* Use valid Scoop manifest syntax.
* Include SHA256 hashes.
* Prefer official download sources.
* Test the manifest with:

```powershell
scoop install <manifest>
```

## Development

Validate manifests before submitting changes.

Useful commands:

```powershell
scoop bucket list
scoop search <package>
scoop info <package>
scoop install <package>
scoop uninstall <package>
```

These commands are part of the standard Scoop workflow.

## License

Unless otherwise specified, the manifests in this repository are released under the MIT License.

Package licenses remain the property of their respective authors.
