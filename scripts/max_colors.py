"""
Script for checking the maximum number of colors in the flag images.
"""

from pathlib import Path

from PIL import Image


FLAG_DIRECTORY = Path("./flaggen")
IMAGE_EXTENSIONS = {
	".bmp",
	".gif",
	".jpeg",
	".jpg",
	".png",
	".tif",
	".tiff",
	".webp",
}


def main() -> None:
	"""Print the highest number of distinct colors found in a flag image."""
	if not FLAG_DIRECTORY.is_dir():
		print(f"Directory not found: {FLAG_DIRECTORY}")
		return

	maximum = 0
	maximum_files: list[Path] = []

	for path in sorted(FLAG_DIRECTORY.rglob("*")):
		if not path.is_file() or path.suffix.lower() not in IMAGE_EXTENSIONS:
			continue

		try:
			with Image.open(path) as image:
				pixel_count = image.width * image.height
				colors = image.convert("RGBA").getcolors(maxcolors=pixel_count)
		except (OSError, ValueError) as error:
			print(f"Skipping {path}: {error}")
			continue

		color_count = len(colors or [])
		if color_count > maximum:
			maximum = color_count
			maximum_files = [path]
		elif color_count == maximum:
			maximum_files.append(path)

	if not maximum_files:
		print(f"No flag images found in {FLAG_DIRECTORY}.")
		return

	print(f"Maximum number of colors: {maximum}")
	for path in maximum_files:
		print(path)


if __name__ == "__main__":
	main()
