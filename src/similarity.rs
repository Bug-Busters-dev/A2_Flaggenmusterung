use std::iter::Sum;

use image::{DynamicImage, GenericImageView, Rgba};

// \Delta^p(A, B) = \left( \frac{1}{|X|} \sum_{x \in X} |d(x, A) - d(x, B)|^p \right)^{1/p}
// A, B \subset X, p >= 1
pub(crate) fn pth_order_mean_hausdorff(
    image1: &DynamicImage,
    image2: &DynamicImage,
    p: f64,
) -> f64 {
    let mut sum = 0.0;
    let mut count = 0;
    for pixel in image1.pixels() {
        println!("Pixel: {:?}", pixel);
        let (x, y, pixel) = pixel;
        let rgba = pixel.0;
        // skip transparent pixels
        if rgba[3] == 0 {
            continue;
        }
        let d1 = distance_to_set((x, y, pixel), image1);
        let d2 = distance_to_set((x, y, pixel), image2);
        sum += (d1 - d2).abs().powf(p);
        count += 1;
    }
    for pixel in image2.pixels() {
        println!("pixel: {:?}", pixel);
        let (x, y, pixel) = pixel;
        let rgba = pixel.0;
        // skip transparent pixels
        if rgba[3] == 0 {
            continue;
        }
        let d1 = distance_to_set((x, y, pixel), image1);
        let d2 = distance_to_set((x, y, pixel), image2);
        sum += (d1 - d2).abs().powf(p);
        count += 1;
    }
    if count == 0 {
        return 0.0;
    }
    (sum / count as f64).powf(1.0 / p)
}
type Pixel = (u32, u32, Rgba<u8>);

// Manhatten Distance from a to b
fn distance(a: (u32, u32), b: (u32, u32)) -> f64 {
    let dx = (a.0 as i32 - b.0 as i32).abs() as f64;
    let dy = (a.1 as i32 - b.1 as i32).abs() as f64;
    dx + dy
}

fn distance_to_set(x: Pixel, A: &DynamicImage) -> f64 {
    let mut min_distance = f64::MAX;
    for pixel in A.pixels() {
        // skip transparent pixels
        if pixel.2[3] == 0 {
            continue;
        }
        if !(x.2 == pixel.2) {
            continue; // skip pixels that are not the same color
        }
        let d = distance((x.0, x.1), (pixel.0, pixel.1));
        if d < min_distance {
            min_distance = d;
        }
    }
    min_distance
}
