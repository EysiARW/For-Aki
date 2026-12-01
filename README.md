# For Aki — Hand-Painted Pink Watercolor Bouquet (Flutter Web + GitHub Pages)

A handcrafted, responsive 60fps Flutter Web gift built on warm off-white cold-press watercolor paper:
- **1-Tap Sealed Blush Envelope**: Opens with a pressed pink wax heart seal (*"for aki"*) so all Retina watercolor textures pre-decode before frame 0.
- **Asymmetric Hand-Painted Pink Bouquet**: Real transparent watercolor peonies, garden roses, sakura twigs, eucalyptus foliage, and silk ribbon bloom organically across mobile and desktop.
- **Tactile Polaroid Print**: Her photo framed in a tilted cream Polaroid held with translucent blush washi tape, with foreground watercolor roses overlapping the Polaroid corners.
- **Handwritten Rose-Pink Love Notes**: Seven scattered notes in unified handwriting hierarchy with hand-drawn ink arrows and underline accents, drifting petals, tap-to-bloom petal puffs, and a quiet handwritten *"bloom again"* replay link (plus `R` / `Space` shortcuts).

## Updating the Center Photo

1. Replace `assets/images/aki_portrait.webp` with another photo (or update `assetPath`, `polaroidCaption`, and `alignment` in `lib/domain/bouquet_content.dart`).
2. Commit and push to GitHub — GitHub Actions rebuilds and publishes automatically.

## Run Locally

```bash
flutter pub get
flutter run -d chrome
```

## Deploy to GitHub Pages

- **Repository**: `https://github.com/EysiARW/For-Aki.git`
- **Live GitHub Pages URL**: `https://eysiarw.github.io/For-Aki/`

1. In GitHub, open **Settings → Pages → Build and deployment → Source** and choose **GitHub Actions**.
2. Pushing or merging to `main` triggers `.github/workflows/deploy-pages.yml`, which runs `flutter analyze`, `flutter test`, builds Flutter Web with `--base-href "/For-Aki/"`, and publishes to GitHub Pages automatically.
