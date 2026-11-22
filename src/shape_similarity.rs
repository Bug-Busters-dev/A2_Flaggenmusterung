// \Delta^p(A, B) = \left( \frac{1}{|X|} \sum_{x \in X} |d(x, A) - d(x, B)|^p \right)^{1/p}
// A, B \subset X, p >= 1
pub(crate) fn pth_order_mean_hausdorff(
    image1: &[(u32, u32)],
    image2: &[(u32, u32)],
    p: f64,
) -> f64 {
    let mut sum = 0.0;
    let mut count = 0;
    for pixel in image1.iter() {
        let (x, y) = *pixel;
        let d2 = distance_to_set((x, y), image2);
        sum += d2.powf(p);
        count += 1;
    }
    for pixel in image2.iter() {
        let (x, y) = *pixel;
        let d2 = distance_to_set((x, y), image1);
        sum += d2.powf(p);
        count += 1;
    }
    if count == 0 {
        return 0.0;
    }
    (sum / count as f64).powf(1.0 / p)
}

// Manhatten Distance from a to b
fn manhattan_distance(a: (u32, u32), b: (u32, u32)) -> f64 {
    let dx = (a.0 as i32 - b.0 as i32).abs() as f64;
    let dy = (a.1 as i32 - b.1 as i32).abs() as f64;
    dx + dy
}
fn euklidean_distance(a: (u32, u32), b: (u32, u32)) -> f64 {
    let dx = (a.0 as i32 - b.0 as i32) as f64;
    let dy = (a.1 as i32 - b.1 as i32) as f64;
    dx * dx + dy * dy
}

fn distance_to_set(x: (u32, u32), a: &[(u32, u32)]) -> f64 {
    if a.is_empty() {
        return f64::INFINITY;
    }

    let mut min_distance = f64::MAX;
    for pixel in a.iter() {
        let d = euklidean_distance((x.0, x.1), (pixel.0, pixel.1));
        if d == 0.0 {
            return 0.0;
        }
        if d < min_distance {
            min_distance = d;
        }
    }
    min_distance.sqrt()
}
