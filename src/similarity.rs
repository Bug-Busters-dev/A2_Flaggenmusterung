use image::DynamicImage;

struct FlagOutline {
    pub width: u32,
    pub height: u32,
    points: Vec<(u32, u32)>,
    dt: Vec<f64>, // dt(x,y) = distance to nearest point in points
}

impl FlagOutline {
    fn new(points: &[(u32, u32)]) -> Self {
        let width = points.iter().map(|(x, _)| *x).max().unwrap_or(0) + 1;
        let height = points.iter().map(|(_, y)| *y).max().unwrap_or(0) + 1;
        let mut dt = vec![f64::MAX; (width * height) as usize];
        for &(x, y) in points {
            dt[(y * width + x) as usize] = 0.0;
        }
        Self {
            width,
            height,
            points: points.to_vec(),
            dt,
        }
    }
}
