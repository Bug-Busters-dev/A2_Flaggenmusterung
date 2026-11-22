use std::sync::LazyLock;
mod color_similarity;
mod outline;
mod shape_similarity;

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
    let shape_similarity = shape_similarity::pth_order_mean_hausdorff(&outline1, &outline2, 2.0);
    let cppc = color_similarity::cppc_similarity(&image1, &image2);
    let color_proportion_similarity =
        color_similarity::color_proportions_similarity(&image1, &image2);
    let score = shape_similarity * 0.5 + cppc * 0.3 + color_proportion_similarity * 0.2;
    println!(
        "Shape similarity: {:.4}, Color similarity: {:.4}, Color proportion similarity: {:.4}, Overall score: {:.4}",
        shape_similarity, cppc, color_proportion_similarity, score
    );
    println!("Execution time: {:?}", START_TIME.elapsed());
}
