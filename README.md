# Nepal Map

An interactive political map of Nepal that runs in your browser: provinces, districts, municipalities and wards. Paint areas with colours, keep several named saves, and download the map as a PDF (with your colours and the names on it).

## Why this exists

A coloured map of Nepal is useful for a class project, a report, an election draft or a presentation. Making one down to the ward often means learning GIS software or tracing borders by hand in an image editor. Nepal Map does the hard part for you: the boundaries are already there, from provinces down to wards, and you only choose the colours.

It runs on your own computer, so your maps stay with you. Your saves live outside the app folder, so updating the app never deletes them, and you can keep as many named versions as you like and come back to any of them.

## Features

- Four detail levels (province, district, municipality, ward), with search
- Fill areas with colours; undo/redo (Ctrl+Z / Ctrl+Y)
- **Saves**: keep several named versions of your map, open any one and keep editing (Ctrl+S); rename, duplicate or delete them
- **Backup**: export all saves to one file and import them again on another PC
- Download the map as a vector **PDF** (A4, A3 or Letter) with names, border legend and scale bar
- **Focus view** (F): hides every control and shows only the map
- Your saves are stored outside the app folder (`%APPDATA%\NepalMap` on Windows, `~/Library/Application Support/NepalMap` on Mac) as plain `.json` files

## Install

**You need** Python 3 and a browser such as Chrome. The launcher does the one-time setup for you.

1. Download this repository (**Code**, then **Download ZIP**, and unzip it) or clone it:
   ```
   git clone https://github.com/rajaneeshacharya321/nepal-map.git
   ```
2. Start it:
   - **Windows:** double-click `Start Nepal Map (Windows).bat`. If Python 3 is missing, install it with `winget install -e --id Python.Python.3.12` (or from [python.org](https://www.python.org/downloads/), ticking "Add python.exe to PATH"), then run the launcher again.
   - **Mac:** open Terminal in the folder and run `chmod +x "Start Nepal Map (Mac).command"` and `xattr -dr com.apple.quarantine .` once, then double-click `Start Nepal Map (Mac).command`. If Python 3 is missing, run `xcode-select --install` first.
3. The map opens at <http://localhost:8017/index.html>. Always use this address: your colours are tied to it, and double-clicking `index.html` will not work.
4. To stop it, press Ctrl+C in the window the launcher opened.

To start it by hand instead, from the `app` folder:

```
py -3 server.py 8017          # Windows
python3 server.py 8017        # Mac and Linux
```

More detail is in `SETUP.txt`.

**If something goes wrong**

- *"Address already in use"*: the map is already running. Open <http://localhost:8017/index.html>.
- *The map stays blank*: you opened the file instead of the `http://localhost` address.
- *Ward level is slow the first time*: the large ward file loads only when you need it.
- *Saves are not kept outside the browser*: start the app with the launcher or `server.py`. A plain `python -m http.server` only keeps data in the browser.

## How to use

1. **Pick a level.** In the Map tab, choose Province, District, Municipality or Ward. Type a name in the search box to find an area quickly.
2. **Paint.** Choose a colour, then click areas on the map to fill them. Use Undo and Redo (Ctrl+Z and Ctrl+Y) to step back and forward, and Reset to clear every colour.
3. **Save your work.** Open the Saves tab, name the map and save it (Ctrl+S saves again later). You can open, rename, duplicate or delete any save, and export all of them as one backup file.
4. **Download a PDF.** Choose Download PDF and pick A4, A3 or Letter. The PDF has your colours, the names, a border legend and a scale bar.
5. **Present it.** Press F for focus view, which hides every control and shows only the map. Press Esc or F to leave it.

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
