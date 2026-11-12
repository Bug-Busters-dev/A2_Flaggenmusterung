// Module for computing color similarity between flags

use std::collections::HashMap;

use image::GenericImageView;

// calculate per pixel color similarity between two images
pub(crate) fn cppc_similarity(image1: &image::DynamicImage, image2: &image::DynamicImage) -> f64 {
    let (width1, height1) = image1.dimensions();
    let (width2, height2) = image2.dimensions();

    if width1 != width2 || height1 != height2 {
        panic!("Images must have the same dimensions for per-pixel color similarity calculation.");
    }

    let mut total_distance = 0.0;
    let mut count = 0;

    for y in 0..height1 {
        for x in 0..width1 {
            let pixel1 = image1.get_pixel(x, y);
            let pixel2 = image2.get_pixel(x, y);

            let distance = color_distance(pixel1, pixel2);
            total_distance += distance;
            count += 1;
        }
    }

    if count == 0 {
        return 0.0;
    }

    total_distance / count as f64
}

/// Collects all distinct colors of an image together with their share
/// (0.0..=1.0) of all pixels. Sorted by share (descending), ties broken by
/// color value, so the result is deterministic.
fn color_histogram(image: &image::DynamicImage) -> Vec<([u8; 4], f64)> {
    let (width, height) = image.dimensions();
    let total = width as f64 * height as f64;
    if total == 0.0 {
        return Vec::new();
    }

    let mut counts: HashMap<[u8; 4], u64> = HashMap::new();
    for (_, _, pixel) in image.pixels() {
        let mut color = pixel.0;
        // all fully transparent pixels count as the same color
        if color[3] == 0 {
            color = [0, 0, 0, 0];
        }
        *counts.entry(color).or_insert(0) += 1;
    }

    let mut histogram: Vec<([u8; 4], f64)> = counts
        .into_iter()
        .map(|(color, n)| (color, n as f64 / total))
        .collect();
    histogram.sort_by(|a, b| b.1.total_cmp(&a.1).then(a.0.cmp(&b.0)));
    histogram
}

/// Greedy color matching:
/// for each color of image1 take the nearest remaining color of image2,
/// remove the matched amount from both and add distance * amount to the total.
/// Result: weighted average color distance (0.0 = identical color distribution).
pub(crate) fn color_proportions_similarity(
    image1: &image::DynamicImage,
    image2: &image::DynamicImage,
) -> f64 {
    const EPS: f64 = 1e-12;

    let histogram1 = color_histogram(image1);
    let mut remaining2 = color_histogram(image2);

    let mut total_distance = 0.0;

    for (color1, mut share1) in histogram1 {
        while share1 > EPS && !remaining2.is_empty() {
            // nearest color in the (remaining) set of image2
            let (idx, distance) = remaining2
                .iter()
                .enumerate()
                .map(|(i, (color2, _))| {
                    (i, color_distance(image::Rgba(color1), image::Rgba(*color2)))
                })
                .min_by(|a, b| a.1.total_cmp(&b.1))
                .unwrap();

            // match as much as both colors have left
            let matched = share1.min(remaining2[idx].1);
            total_distance += distance * matched;

            share1 -= matched;
            remaining2[idx].1 -= matched;

            // delete the color from the set once it is used up
            if remaining2[idx].1 <= EPS {
                remaining2.remove(idx);
            }
        }
    }

    total_distance
}

fn color_distance(pixel1: image::Rgba<u8>, pixel2: image::Rgba<u8>) -> f64 {
    let r_diff = pixel1[0] as f64 - pixel2[0] as f64;
    let g_diff = pixel1[1] as f64 - pixel2[1] as f64;
    let b_diff = pixel1[2] as f64 - pixel2[2] as f64;
    let brightness_diff = pixel1[3] as f64 - pixel2[3] as f64;

    (r_diff * r_diff + g_diff * g_diff + b_diff * b_diff + brightness_diff * brightness_diff).sqrt()
}
