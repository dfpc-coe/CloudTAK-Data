# CHANGELOG

## Emoji Cheatsheet
- :pencil2: doc updates
- :bug: when fixing a bug
- :rocket: when making general improvements
- :white_check_mark: when adding tests
- :arrow_up: when upgrading dependencies
- :tada: when adding new features

## Version History

### Pending Release

- :tada: Add a `Sensor/Laser Rangefinder` icon to the `CloudTAK` iconset
- :tada: Add `custom/generate-all.sh` to refresh the planet, build each map in `MAPS` and publish it to `PUBLISH_DIR`
- :tada: Add `custom/compose.yaml` to run `generate-all.sh` in a container on a monthly schedule
- :rocket: Log planet download progress and drop the AWS CLI requirement
- :bug: Keep the previous output as `<name>.prev.pmtiles` so basemap and snapping builds no longer fail when one exists

### v1.3.2

- :tada: Add a generic `Service/911 Call` icon to the `CloudTAK` iconset

### v1.3.1

- :tada: Add a generic `Service/911 Call` icon to the `CloudTAK` iconset

### v1.3.0

- :rocket: Move shared map builder functions into `custom/utils`
- :tada: Build Planetiler from source when missing and prompt to update when behind upstream
- :rocket: Store iconsets as directories in `iconsets/<name>/` and build them into `dist/iconsets/<name>.zip` with `npm run build`, which validates each `iconset.xml` against its files and packages them with `@tak-ps/node-cot`
- :tada: Add `CloudTAK` iconset of SVG vehicle and 911 call type icons

### v1.2.0

- :bug: Fix PNGs that didn't strictly follow the spec

### v1.1.0

- :rocket: Add Basemaps

### v1.0.0

- :rocket: Initial Config

