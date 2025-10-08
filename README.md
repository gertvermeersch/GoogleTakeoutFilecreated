# Google Photos Metadata Fixer

A bash script that processes Google Photos Takeout archives and applies the original photo/video timestamps to file system metadata. This is particularly useful when migrating to platforms like Nextcloud where timeline applications (like Memories) rely on file timestamps rather than EXIF data.

## What it does

When you export your photos from Google Photos via Google Takeout, each media file comes with a corresponding `.supplemental-metadata.json` file containing the original timestamp when the photo or video was taken. This script:

1. Recursively scans a directory for `*.supplemental-metadata.json` files
2. Extracts the `photoTakenTime.timestamp` from each JSON file
3. Converts the Unix timestamp to a readable date format
4. Uses ExifTool to set both `FileCreateDate` and `FileModifyDate` on the corresponding media file

## Prerequisites

Before running this script, you need to install the following tools:

### ExifTool
**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install libimage-exiftool-perl
```

**macOS (using Homebrew):**
```bash
brew install exiftool
```

**CentOS/RHEL/Fedora:**
```bash
# Fedora
sudo dnf install perl-Image-ExifTool

# CentOS/RHEL (enable EPEL first)
sudo yum install epel-release
sudo yum install perl-Image-ExifTool
```

### jq (JSON processor)
**Ubuntu/Debian:**
```bash
sudo apt install jq
```

**macOS (using Homebrew):**
```bash
brew install jq
```

**CentOS/RHEL/Fedora:**
```bash
# Fedora
sudo dnf install jq

# CentOS/RHEL
sudo yum install jq
```

## Usage

### Make the script executable
```bash
chmod +x write_metadata.sh
```

### Basic usage (current directory)
```bash
./write_metadata.sh
```

### Specify a directory
```bash
./write_metadata.sh /path/to/google-photos-takeout
```



## Example

Given a Google Takeout structure like this:
```
Photos/
├── IMG_1234.jpg
├── IMG_1234.jpg.supplemental-metadata.json
├── VID_5678.mp4
└── VID_5678.mp4.supplemental-metadata.json
```

The script will:
1. Read `IMG_1234.jpg.supplemental-metadata.json`
2. Extract the timestamp (e.g., `1609459200` for 2021-01-01 00:00:00)
3. Apply this timestamp to `IMG_1234.jpg` file system metadata
4. Repeat for all media files

## Output

The script provides detailed output showing its progress:
```
📄 Found: /path/to/IMG_1234.jpg.supplemental-metadata.json
🕒 Timestamp: 1609459200
✅ Setting time on: /path/to/IMG_1234.jpg → 2021:01:01 00:00:00
```

## Use Cases

- **Nextcloud Migration**: When uploading photos to Nextcloud, the Memories app will correctly display photos in chronological order
- **File Organization**: Helps maintain proper chronological sorting in file managers
- **Backup Systems**: Ensures backup tools preserve the original photo timestamps
- **Media Libraries**: Useful for any media management system that relies on file timestamps

## Important Notes

- The script processes files **in place** and overwrites the original files (using ExifTool's `-overwrite_original` flag)
- Only files with valid timestamps in their JSON metadata will be processed
- The script is safe to run multiple times on the same directory
- It will skip any JSON files that don't have a corresponding media file

## Troubleshooting

### "Command not found" errors
Make sure both `exiftool` and `jq` are installed and available in your PATH.

### Permission errors
Ensure you have write permissions to the directory containing your photos:
```bash
chmod -R u+w /path/to/photos
```

### No matching media files
This usually means the JSON file doesn't have a corresponding media file with the expected name. The script will show a warning and continue processing other files.

## License

This script is provided as-is for personal use. Feel free to modify and distribute as needed.