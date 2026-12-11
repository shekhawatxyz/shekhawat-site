+++
title = "Local Jupyter setup for fast.ai and ML research (working notes)"
date = '2026-12-11'
draft = true
series = "AI Journey"
tags = ["fast.ai", "Jupyter", "tooling"]
+++

Raw notes for a future post. Not edited prose. Setup choices, commands, links and problems encountered on 11 December 2026. Do not treat all optional integrations as tested.

## Motivation and decisions

Kaggle's browser editor is frustrating for writing/debugging code; wanted local LSP, Vim motions, inline figures, interactive sliders/widgets, diagrams, real .ipynb files, and the ability to use cheap/free remote GPUs only when needed. Develop on CPU with small datasets, then execute the same notebook on Colab/Kaggle; Modal for custom GPU functions/runs. GitHub is the source of truth, not a cloud notebook session. Keep the existing Hugo/Poison website; no migration to Fastship.

Machine: Manjaro Linux, KDE, zsh, Ghostty, Brave Nightly. Repository: ~/src/fastai-2022 ([GitHub](https://github.com/shekhawatxyz/fastai-2022), master). Structure: part1/, part2/, experiments/, notes/. Existing Neovim config: [kickstart.nvim fork](https://github.com/shekhawatxyz/kickstart.nvim), master; configured Pyright, Ruff, Blink.cmp, Mason, Conform, Telescope, Which-key and Tree-sitter. Backed up via git push origin master from ~/.config/nvim.

## Notebook frontend alternatives investigated

- [Jupynvim](https://github.com/sheng-tse/jupynvim): native .ipynb round-trip, real kernels, kernel and static LSP completion, inline images and plots, remote SSH support, Rust backend. Ghostty 1.3+ and Neovim 0.11+ for full image support; placeholder image renderer preferred for scrolling. Rich web engine exists, but README explicitly says ipywidget buttons/sliders cannot yet be manipulated in editor. Not selected as primary frontend because widgets are important.
- [Molten](https://github.com/benlubas/molten-nvim), [Jupytext.nvim](https://github.com/GCBallesteros/jupytext.nvim), [Otter](https://github.com/jmbuhr/otter.nvim), [Quarto.nvim](https://github.com/quarto-dev/quarto-nvim), [image.nvim](https://github.com/3rd/image.nvim): established modular solution, more glue and conversion.
- [ipynvim](https://github.com/sunbluesome/ipynvim), [Jove](https://github.com/nghiant03/jove.nvim), [nvim-jupyter](https://github.com/abdelwahab-7/nvim-jupyter): alternatives.
- [Neopyter](https://github.com/SUSTech-data/neopyter) bridges actual Neovim and browser JupyterLab; [Jupyter Ascending](https://github.com/RitschAlex/jupyter_ascending.nvim) syncs Python source and notebooks. Optional, not configured.
- Community discussion: [what people use](https://www.reddit.com/r/neovim/comments/1w1rubg/what_do_yall_use_for_jupyter_notebooks/), [Jupynvim announcement](https://www.reddit.com/r/neovim/comments/1t505hz/jupynvim_edit_ipynb_files_in_neovim_with_real/).
- Chosen: local JupyterLab + Vim emulation, not actual Neovim. Browser widgets and native notebook saving take priority. Neovim remains the editor for ordinary modules.

## Installation and daily launch

Use the existing project .venv; do not install into system Python or ~/.config/nvim.

```sh
cd ~/src/fastai-2022
source .venv/bin/activate
uv pip install fastai nbdev fastship jupyterlab jupyterlab-vim \
  jupyterlab-lsp python-lsp-server basedpyright ruff \
  jupyterlab-code-formatter jupyterlab-git nbdime jupytext \
  ipykernel pip ipywidgets ipympl matplotlib seaborn plotly \
  anywidget pandas numpy scipy graphviz tqdm modal isort black
python3 -m ipykernel install --user --name fastai --display-name "Python (fastai)"
```

Optional system Graphviz executable: `sudo pacman -S --needed graphviz`. Optional Quarto for traditional nbdev docs: `nbdev-install-quarto`. Latest nbdev/Fastship: `uv pip install --upgrade nbdev fastship`. Exact installed versions not recorded; capture later via `uv pip freeze`. Don't upgrade course dependencies unnecessarily.

Add to ~/.zshrc:
```sh
alias fastlab='cd ~/src/fastai-2022 && source .venv/bin/activate && jupyter lab'
```
Then launch with `fastlab`. Start fresh shell with `exec zsh`; re-sourcing .zshrc revealed alias/function conflicts for wip and morning; fix those definitions separately. Python is aliased to python3; verify with python3 -c 'import sys; print(sys.executable)'.

Inside Jupyter: Kernel > Change Kernel > Python (fastai). Verify:
```python
import sys
print(sys.executable)
```
Expected path under /home/parakram/src/fastai-2022/.venv/bin/. Kernel registration is one time. Use %pip install rather than !pip install: the former targets the running kernel, the latter may find system pip and trigger PEP 668 externally-managed-environment. Do not use --break-system-packages.

## JupyterLab settings

[JupyterLab settings directories](https://jupyterlab.readthedocs.io/en/stable/user/directories.html): ~/.jupyter/lab/user-settings/ (or JUPYTERLAB_SETTINGS_DIR). JSON5 files named extension/plugin.jupyterlab-settings. Back up before editing; merge rather than clobber existing preferences. Stop server before changes, then restart.

Desired configuration (some settings were attempted via CLI; verify installed schemas and actual saved values):
- @jupyterlab/notebook-extension/tracker: codeCellConfig.lineNumbers=true, tabSize=4, matchBrackets=true, autoClosingBrackets=true; autoRenderMarkdownCells=true.
- @jupyterlab/docmanager-extension/plugin: autosaveInterval=30.
- Dark theme (already visible).
- Language Servers: Basedpyright priority 100, pylsp priority 50, basedpyright.analysis.typeCheckingMode basic; autoImportCompletions and autoSearchPaths true. pylsp was detected in screenshot; Basedpyright was initially not installed. Inspect status after restart.
- Completion: continuousHinting=true where supported by installed extension schema.
- Formatter: preferences.default_formatter.python = "ruffformat"; formatOnSave=false to avoid rewriting course notebooks. Screenshot later showed isort still selected/missing; install isort and black as fallback, verify actual settings rather than assume script succeeded.
- Vim and Git extension visible in UI. Keep browser settings independent of source repository.

Links: [JupyterLab LSP](https://github.com/jupyter-lsp/jupyterlab-lsp), [Basedpyright](https://github.com/DetachHead/basedpyright), [Ruff](https://docs.astral.sh/ruff/), [formatter configuration](https://jupyterlab-code-formatter.readthedocs.io/configuration.html), [Git extension](https://github.com/jupyterlab/jupyterlab-git), [nbdime](https://nbdime.readthedocs.io/).

## Commands, help and bindings

Ctrl+Shift+C: command palette (search registered UI commands and shortcuts); Settings > Keyboard Shortcuts for full bindings; Ctrl+I contextual help; Tab completion; Shift+Tab signature; Ctrl-hover LSP help; Alt-click definition, Alt+o jump back, F2 rename (extension defaults, may conflict with Vim).

Notebook command mode: Shift+Esc reliably exits Vim editing; Enter enters cell Normal mode, i insert. Shift+Enter run and advance; Ctrl+Enter run current; Alt+Enter run and insert below; Ctrl+S / :w save. Vim extension: :q exits to command mode, Ctrl+j/k select next/previous cell, o/O insert below/above in command mode, gg/G first/last, dd cut, yy copy, p paste, u undo cell action. Standard Jupyter bindings a/b, m/y, dd etc can be overridden by Vim plugin; consult actual command palette. No separate Which-key plugin or binding added.

References: [JupyterLab commands](https://jupyterlab.readthedocs.io/en/stable/user/commands.html), [Vim extension bindings](https://github.com/jupyterlab-contrib/jupyterlab-vim#key-bindings), [IPython magics](https://ipython.readthedocs.io/en/stable/interactive/magics.html).

Inside cells: %quickref, %lsmagic, %magic, %debug?, object?, object??, help(object), dir(object), %whos, %pwd, %cd, %time, %%timeit, %debug, %pdb on, %run, !shell-command, %%bash. For editing modules in Neovim: %load_ext autoreload then %autoreload 2.
CLI help inside cells: !nbdev-help, !ship-help, !colab --help, !modal --help, !ruff --help, !git --help. Terminal local docs: .venv/bin/python -m pydoc -b.

Optional local custom magic (suggested, not confirmed installed): ~/.ipython/profile_default/startup/10-man.py:
```python
import os, shlex, subprocess
from IPython.core.magic import register_line_magic

@register_line_magic
def man(line):
    if not line.strip():
        print("Usage: %man COMMAND")
        return
    result = subprocess.run(
        ["man", *shlex.split(line)],
        env={**os.environ, "MANPAGER": "cat"},
        capture_output=True, text=True,
    )
    print(result.stdout or result.stderr)
```
Restart kernel, %man git etc. Local-only magic, not portable to Colab. [Custom magics docs](https://ipython.readthedocs.io/en/stable/config/custommagics.html).

## Visualization and unresolved lag

Interactive sliders worked; image/diagram updates choppy even after trying in-place Matplotlib updates. Initial example recreated figures on every slider movement, causing >20 figures warning: plt.close("all"); use %matplotlib inline for redraw-and-close, or %matplotlib widget (ipympl) with persistent figure. Choppiness persisted even with persistent plot; cause not established. Bare slider smooth. GPU report showed hardware accelerated canvas, compositing, rasterization, WebGL; Vulkan/WebGPU disabled not material for ordinary Matplotlib. Brave Nightly on Manjaro; Firefox comparison and top -o %CPU suggested, not performed/confirmed. No graphics driver changes. Stop optimizing and work.

Lesson 3 quadratic fit (equivalent reproduction, not verbatim Jeremy code), [lesson](https://course.fast.ai/Lessons/lesson3), [lecture](https://www.youtube.com/watch?v=hBBOjCiFcuo) around 23:36:
```python
%matplotlib inline
import numpy as np
import matplotlib.pyplot as plt
from ipywidgets import interact
rng = np.random.default_rng(42)
x = np.linspace(-2, 2, 50)
y = 3*x**2 + 2*x + 1 + rng.normal(0, 1, len(x))

@interact(a=(-5., 5., .1), b=(-5., 5., .1), c=(-5., 5., .1))
def fit(a=1., b=1., c=1.):
    pred = a*x**2 + b*x + c
    fig, ax = plt.subplots()
    ax.scatter(x, y)
    ax.plot(x, pred, color="red")
    ax.set_ylim(-5, 20)
    ax.set_title(f"MAE: {np.abs(y-pred).mean():.3f}")
    plt.show()
    plt.close(fig)
```
Other smoke tests: ipywidgets.FloatSlider; %matplotlib widget; Plotly Surface with meshgrid; Graphviz Digraph; Seaborn heatmap; tqdm.notebook. [ipywidgets](https://ipywidgets.readthedocs.io/), [ipympl](https://matplotlib.org/ipympl/), [Plotly](https://plotly.com/python/), [Graphviz](https://graphviz.org/).

## Git and remote compute

Save with Ctrl+S or :w directly to native .ipynb. No need to shut down server, export, or convert.
```sh
cd ~/src/fastai-2022
git status
git add path/to/notebook.ipynb
git commit -m "Update lesson notebook"
git push origin master
```
Inspect changes; don't blindly include scratch Untitled notebooks, .venv, datasets, checkpoints or credentials. GitHub repo is source of truth.

Colab CLI already installed; [official repository](https://github.com/googlecolab/google-colab-cli). Example:
```sh
colab new -s fastai --gpu T4
colab exec -s fastai -f path/to/notebook.ipynb
colab stop -s fastai
```
Writes an output notebook alongside input; GPU availability depends on account. Can also open GitHub notebook at https://colab.research.google.com/github/shekhawatxyz/fastai-2022/blob/master/PATH.ipynb or upload it. SSH integration via Colab CLI ProxyCommand exists but not set up. Local files/dependencies not automatically present remotely. Use explicit dependency setup, data downloads and artifact retrieval.
[Kaggle CLI](https://github.com/Kaggle/kaggle-cli): batch kernels push/status/output, requires notebook metadata and authentication. Not required for local editing.
[Modal notebook integration](https://modal.com/docs/guide/jupyter-notebooks): uv pip install modal; modal setup; app.function(gpu="T4", image=...) and with app.run(): fn.remote(...). Match Python and relevant library versions for serialized notebook functions. Not confirmed tested; GPU costs/credits apply.
Device-agnostic PyTorch: torch.device("cuda" if torch.cuda.is_available() else "cpu"), move model and tensors consistently. Small CPU smoke tests before GPU runs; CUDA-specific bugs still need GPU tests.

## nbdev and Fastship

[nbdev](https://nbdev.fast.ai/) traditional notebook-to-library workflow, optional Quarto docs, nbdev-export/test/prepare/preview/install-hooks. [Fastship](https://ship.fast.ai/blog/introducing-fastship.html) successor, announced Dec 2 2026; [getting started](https://ship.fast.ai/getting_started.html), [walkthrough](https://ship.fast.ai/tutorials/tutorial.html). Supports notebooks plus plain Python, docs, tests, Git cleanup/diffs, publishing and llms.txt, without Quarto. ship-new world-model --nb; ship-export; ship-sync; ship-test; ship-prepare; ship-preview. Use #| default_exp model and #| export in notebook cells for library generation. Do not run ship-release casually (publishes). Existing fastai-2022 root lacks nbdev settings.ini/pyproject.toml on GitHub; it is a course repository, not an nbdev package. Do not initialize/migrate it just to use notebook tooling. Use nbdev utilities as needed, Fastship for a new research package if useful. Neither is a GPU provider or notebook editor.

## Future post

Add screenshots of JupyterLab settings, widget output, native notebook files, command palette, Git and the actual research workflow. Capture versions, verify configurations, compare browser responsiveness if worth it. Separate what worked from recommendations. Main point: local editing and remote compute are independent; spend time learning and shipping rather than optimizing tooling.
