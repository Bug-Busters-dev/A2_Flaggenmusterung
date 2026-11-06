use image;
use image::GenericImageView;
use std::any::type_name;
use std::io::Cursor;
mod outline;
mod similarity;
mod similarity_brute_force;

fn main() {
    let img1: image::DynamicImage = image::open("./flaggen/Deutschland.png").unwrap();
    let img2 = image::open("./flaggen/Deutschland.png").unwrap();
    let outline1 = outline::generate_outline(&img1);
    let outline2 = outline::generate_outline(&img2);

    // save the outline images to files
    outline1.save("./out/Deutschland_outline1.png").unwrap();
    outline2.save("./out/Deutschland_outline2.png").unwrap();

    let hausdorff_distance =
        similarity_brute_force::pth_order_mean_hausdorff(&outline1, &outline2, 2.0);
    println!("Hausdorff distance: {}", hausdorff_distance);
}
