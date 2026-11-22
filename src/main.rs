use std::{env, error::Error, fs, path::Path, process::ExitCode, time::Instant};

use image::DynamicImage;
use rayon::prelude::*;

mod color_similarity;
mod outline;
mod shape_similarity;

const EXAMPLES: [&str; 4] = ["Deutschland", "Costa Rica", "Peru", "Nepal"];

struct Flag {
    name: String,
    image: DynamicImage,
    outline: Vec<(u32, u32)>,
    outline_image: DynamicImage,
}

impl Flag {
    fn load(path: &Path) -> Result<Self, Box<dyn Error>> {
        let name = path
            .file_stem()
            .and_then(|s| s.to_str())
            .ok_or_else(|| format!("Ungültiger Ländername: {}", path.display()))?;
        let image = image::open(path).map_err(|e| format!("{}: {e}", path.display()))?;
        let outline = outline::generate_outline(&image);
        let outline_image = outline::image_from_outline(&outline, image.width(), image.height());
        Ok(Self {
            name: name.to_owned(),
            image,
            outline,
            outline_image,
        })
    }

    fn compare(&self, other: &Flag) -> Comparison {
        let shape_similarity =
            shape_similarity::pth_order_mean_hausdorff(&self.outline, &other.outline, 2.0);
        let cppc = color_similarity::cppc_similarity(&self.image, &other.image);
        let color_proportion_similarity =
            color_similarity::color_proportions_similarity(&self.image, &other.image);
        let score = shape_similarity * 0.5 + cppc * 0.3 + color_proportion_similarity * 0.2;
        Comparison {
            shape_similarity,
            cppc,
            color_proportion_similarity,
            score,
        }
    }
}

struct Comparison {
    shape_similarity: f64,
    cppc: f64,
    color_proportion_similarity: f64,
    score: f64,
}

fn load_flags() -> Result<Vec<Flag>, Box<dyn Error>> {
    let mut flags: Vec<Flag> = Vec::new();
    for entry in fs::read_dir("flaggen")? {
        let path = entry?.path();
        if path
            .extension()
            .is_some_and(|ext| ext.eq_ignore_ascii_case("png"))
        {
            let flag = Flag::load(&path)?;
            if let Some(first) = flags.first() {
                if first.outline_image.width() != flag.outline_image.width()
                    || first.outline_image.height() != flag.outline_image.height()
                {
                    return Err(format!("Abweichende Bildgröße: {}", path.display()).into());
                }
            }
            flags.push(flag);
        }
    }
    if flags.len() < 2 {
        return Err("Im Ordner flaggen werden mindestens zwei Flaggen benötigt.".into());
    }
    flags.sort_by(|a, b| a.name.cmp(&b.name));
    Ok(flags)
}

fn print_neighbors(flags: &[Flag], name: &str) -> Result<(), Box<dyn Error>> {
    let query = name.to_lowercase();
    let flag = flags
        .iter()
        .find(|f| f.name.to_lowercase() == query)
        .ok_or_else(|| format!("Unbekanntes Land: {name}"))?;
    let mut matches: Vec<_> = flags
        .par_iter()
        .filter(|other| other.name != flag.name)
        .map(|other| (&other.name, flag.compare(other).score))
        .collect();
    matches.sort_by(|a, b| a.1.total_cmp(&b.1));

    println!(
        "Die ähnlichsten Flaggen zu {} (kleinste Distanz zuerst):",
        flag.name
    );
    for (rank, (name, score)) in matches.iter().take(5).enumerate() {
        println!("{:2}. {name}  {score:.4}", rank + 1);
    }
    Ok(())
}

fn print_pairs(flags: &[Flag]) {
    let mut pairs = Vec::new();
    let mut perfect_matches = 0;
    'pairs: for (i, first) in flags.iter().enumerate() {
        let comparisons: Vec<_> = flags[i + 1..]
            .par_iter()
            .map(|second| (second, first.compare(second).score))
            .collect();
        for (second, score) in comparisons {
            pairs.push((&first.name, &second.name, score));
            // No distance can beat zero. Later ties follow these pairs by name.
            if score == 0.0 {
                perfect_matches += 1;
                if perfect_matches == 10 {
                    break 'pairs;
                }
            }
        }
    }
    pairs.sort_by(|a, b| a.2.total_cmp(&b.2));

    println!("Die ähnlichsten Flaggenpaare (kleinste Distanz zuerst):");
    for (rank, (first, second, score)) in pairs.iter().take(10).enumerate() {
        println!("{:2}. {first} – {second}  {score:.4}", rank + 1);
    }
}

fn original_comparison() -> Result<(), Box<dyn Error>> {
    let start = Instant::now();
    let first = Flag::load(Path::new("flaggen/Burkina Faso.png"))?;
    let second = Flag::load(Path::new("flaggen/Botswana.png"))?;
    for flag in [&first, &second] {
        flag.outline_image
            .save(format!("./out/{}_outline.png", flag.name))?;
    }
    let result = first.compare(&second);
    println!("Shape similarity: {:.4}, Color similarity: {:.4}, Color proportion similarity: {:.4}, Overall score: {:.4}",
        result.shape_similarity, result.cppc, result.color_proportion_similarity, result.score);
    println!("Execution time: {:?}", start.elapsed());
    Ok(())
}

fn run() -> Result<(), Box<dyn Error>> {
    let query = env::args().skip(1).collect::<Vec<_>>().join(" ");
    match query.as_str() {
        "" => original_comparison(),
        "--paare" => {
            print_pairs(&load_flags()?);
            Ok(())
        }
        "--beispiele" => {
            let flags = load_flags()?;
            for name in EXAMPLES {
                print_neighbors(&flags, name)?;
                println!();
            }
            print_pairs(&flags);
            Ok(())
        }
        "--hilfe" | "--help" | "-h" => {
            println!("Ohne Argumente: Vergleich von Burkina Faso und Botswana\nLAND: fünf ähnlichste Flaggen\n--paare: zehn ähnlichste Flaggenpaare\n--beispiele: vier BWINF-Beispielländer und zehn Paare");
            Ok(())
        }
        option if option.starts_with('-') => {
            Err(format!("Unbekannte Option: {option} (siehe --hilfe)").into())
        }
        name => print_neighbors(&load_flags()?, name),
    }
}

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("{error}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn equal_outlines_with_different_colors_have_positive_distance() {
        let germany = Flag::load(Path::new("flaggen/Deutschland.png")).unwrap();
        let bulgaria = Flag::load(Path::new("flaggen/Bulgarien.png")).unwrap();
        assert_eq!(germany.outline, bulgaria.outline);

        let comparison = germany.compare(&bulgaria);
        assert_eq!(comparison.shape_similarity, 0.0);
        assert!(comparison.cppc > 0.0);
        assert!(comparison.color_proportion_similarity > 0.0);
        assert!(comparison.score > 0.0);
        println!("Deutschland / Bulgarien: {:.4}", comparison.score);

        let identical = germany.compare(&germany);
        assert_eq!(identical.shape_similarity, 0.0);
        assert_eq!(identical.cppc, 0.0);
        assert_eq!(identical.color_proportion_similarity, 0.0);
        assert_eq!(identical.score, 0.0);
    }
}
