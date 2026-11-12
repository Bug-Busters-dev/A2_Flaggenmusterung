use image;
use std::sync::LazyLock;
mod outline;
mod similarity;
mod similarity_brute_force;

const COUNTRY1: &str = "Burkina Faso";
const COUNTRY2: &str = "Botswana";

static START_TIME: LazyLock<std::time::Instant> = LazyLock::new(std::time::Instant::now);

fn main() {
    LazyLock::<std::time::Instant>::force(&START_TIME);

    let img1 = image::open(&format!("./flaggen/{}.png", COUNTRY1)).unwrap();
    let img2 = image::open(&format!("./flaggen/{}.png", COUNTRY2)).unwrap();
    let outline1 = outline::generate_outline(&img1);
    let outline2 = outline::generate_outline(&img2);

    let image1 = outline::image_from_outline(&outline1, img1.width(), img1.height());
    let image2 = outline::image_from_outline(&outline2, img2.width(), img2.height());

    image1
        .save(&format!("./out/{}_outline.png", COUNTRY1))
        .unwrap();
    image2
        .save(&format!("./out/{}_outline.png", COUNTRY2))
        .unwrap();

    let hausdorff_distance =
        similarity_brute_force::pth_order_mean_hausdorff(&outline1, &outline2, 2.0);
    println!("Hausdorff distance: {}", hausdorff_distance);
    println!("Execution time: {:?}", START_TIME.elapsed());
}
