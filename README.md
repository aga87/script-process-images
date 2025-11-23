
# Script to Resize and Compress Images

## Image processing rules:

- Always resize to max width 2500px first.
- Choose the highest quality that results in a final file size ≤ 500 KB.
- Never go below 70% quality. If ≤ 500 KB can’t be reached with quality ≥ 70, keep 70% quality even if the file is larger.
- Save the final image in the same folder with prefix lq_.
    - If a file with the same name (e.g., lq_<filename>.jpg) already exists, it will be silently overwritten.


## Environment Setup (macOS)

Install brew - [How to Install Homebrew on a Mac](https://ralphjsmit.com/install-homebrew-macos)


Install ImageMagick and jpegoptim if not already installed:

```shell
brew install imagemagick jpegoptim
```


## Usage 

Execute the script from the terminal:

```shell
/path/to/scripts/process_images.sh /path/to/images
```

Example - execute from current folder:

```shell
./process_images.sh /path/to/folder
```