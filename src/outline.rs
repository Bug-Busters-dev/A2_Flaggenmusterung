use image::{DynamicImage, GenericImage, GenericImageView};

/// Generates an outline of the given image.
pub fn generate_outline(image: &DynamicImage) -> Vec<(u32, u32)> {
    let (width, height) = image.dimensions();

    let mut outline_points = Vec::new();
    for y in 0..height {
        for x in 0..width {
            let pixel = image.get_pixel(x, y);
            let rgba = pixel.0;
            // check top left, left, buttom left and top for color difference
            for (dx, dy) in [(-1, -1), (-1, 0), (-1, 1), (0, -1)].iter() {
                let nx = x as i32 + dx;
                let ny = y as i32 + dy;
                if nx >= 0 && ny >= 0 && nx < width as i32 && ny < height as i32 {
                    let neighbor_pixel = image.get_pixel(nx as u32, ny as u32);
                    let neighbor_rgba = neighbor_pixel.0;
                    if rgba != neighbor_rgba {
                        // Set the outline pixel to black with full opacity
                        outline_points.push((x, y));

                        break;
                    }
                }
            }
        }
    }

    outline_points
}
