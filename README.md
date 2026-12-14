# Nepal Map

An interactive political map of Nepal that runs in your browser: provinces, districts, municipalities and wards. Paint areas with colours, keep several named saves, and download the map as a PDF (with your colours and the names on it).

## Features

- Four detail levels (province, district, municipality, ward) with search
- Fill areas with colours; undo/redo (Ctrl+Z / Ctrl+Y)
- **Saves**: keep several named versions of your map, open any one and keep editing (Ctrl+S)
- Download the map as a vector **PDF** (A4, A3 or Letter) with names, border legend and scale bar
- **Focus view** (F): hides every control and shows only the map
- Your saves are stored outside the app folder (`%APPDATA%\NepalMap` on Windows, `~/Library/Application Support/NepalMap` on Mac), so updating the app never deletes them

## Run it

Download the folder, then double-click:

- Windows: `Start Nepal Map (Windows).bat`
- Mac: `Start Nepal Map (Mac).command` (if macOS says permission denied: `chmod +x "Start Nepal Map (Mac).command"` once)

The first run sets things up (it needs Python 3). The map opens at <http://localhost:8017/index.html>. Manual steps are in `SETUP.txt`.

Or by hand, from the `app` folder:

```
python server.py 8017
```

## Layout

```
Start Nepal Map (Windows).bat
Start Nepal Map (Mac).command
SETUP.txt
app/
  index.html        the whole app
  server.py         local server that also stores your saves
  data/min/         optimised map data used by the app
  tools/optimize_data.js
```

`app/data/wards.geojson` (the full-size ward file, about 130 MB) is too large for GitHub and is not included. The app uses the optimised copies in `app/data/min/`.

## Data

The boundary files in `app/data/` are third-party data. The MIT licence below covers the code in this repository, not those files. Check the data's own licence and credit its source before reusing or redistributing it.

## Licence

The code is released under the [MIT Licence](LICENSE).
