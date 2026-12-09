+++
date = '2026-12-09'
lastmod = '2026-12-09'
title = "fast.ai Lesson 2: Bearing the burden of free GPUs"
description = "Training, cleaning and deploying a bear classifier with fastai, Gradio and Hugging Face Spaces, on free compute."
social_image = "/images/lesson-2/kaggle-queue.webp"
social_image_alt = "Kaggle notebook waiting for a session at queue position 1867."
series = "AI Journey"
tags = ["fast.ai"]
+++

Hari Om!

This is a loose account of the [second lesson of the 2022 fast.ai video lecture series](https://course.fast.ai/Lessons/lesson2.html). As with [Lesson 1](/blog/lesson-1/), I am following the lectures rather than working sequentially through [fastbook](https://github.com/fastai/fastbook). Here the main aim is to put our model into production. We train a model to classify images, which can take up a lot of GPU time, and then we also want this to work for people. Most people who would use your web app or, if you are a good programmer, native app would simply not have the GPU resources, and you do not need them for this particular model.

What happens is that once the model is done training, the smaller ones, like this image classifier, can run on simple CPUs for inference, as all the heavy lifting of adjusting the weights has already been done by us. In this lesson Jeremy uses [Gradio](https://www.gradio.app/) and [Hugging Face Spaces](https://huggingface.co/spaces) for simple free deployments. The good part about the current day is that LLMs are great for total noobs and you can have them guide you to a successful deployment and learn each and every command they use, which would make you a better programmer.

- [Watch Lesson 2 on YouTube](https://www.youtube.com/watch?v=F4tvM4Vb3A0)
- [Jeremy's Lesson 2 notebook and resources](https://course.fast.ai/Lessons/lesson2.html#resources)
- [My bear classifier notebook](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson02-bear-classifier.ipynb) ([Open in Colab](https://colab.research.google.com/github/shekhawatxyz/fastai-2022/blob/master/experiments/lesson02-bear-classifier.ipynb))
- [Try my deployed bear classifier](https://huggingface.co/spaces/parakram/bear) ([source files](https://huggingface.co/spaces/parakram/bear/tree/main))

## GPU for the poor

I was using [Kaggle](https://www.kaggle.com/code) up until now since my machine, despite having 32 gigs of RAM, lacks a GPU suitable for training. [Colab](https://colab.research.google.com/) barely works for me, and today I was queued at number 1867 on Kaggle. I somehow lucked into getting a GPU on Colab.

![My Kaggle notebook waiting at queue position 1867.](/images/lesson-2/kaggle-queue.webp)

I signed up for [Saturn Cloud](https://saturncloud.io/try/), [Lightning AI](https://lightning.ai/), etc. Saturn advertises 150 hours a **month** of free compute (not necessarily 150 GPU hours; check the actual quota on your account) and also offers persistent storage, unlike the temporary Colab runtime. If you are in my situation, please debug and do your code rewrites with the GPU off and only use it when you need to train. These experiments take longer than you expect; the time you need the GPU for is at most a few minutes for the sort of things we are doing here.

I will post about newer free, no-credit-card-needed notebook providers with GPUs and replenishing quotas soon.

## Mama Bear

I did not get any new data of my own for this lesson. It is very close to the first lesson, or rather it can be seen as a continuation of the first lesson. You train and then you deploy and serve. I stuck with the simple bear classifier and faced some API compatibility issues, which are common. I bring them up to tell others who are completely green to programming that these are normal things that you should not worry about. Python has good error messages, and you should read them and check whether the package or its API has changed.

The first issue was that fastbook's old `search_images_ddg` function failed with `KeyError: 'results'`. There is already an [open pull request (#704) to update the Chapter 2 image search workflow](https://github.com/fastai/fastbook/pull/704). Rather than fiddle with the source code, I used the same approach as in Lesson 1, with the [ddgs package](https://github.com/deedy5/ddgs).

![The original fastbook search_images_ddg call failing with KeyError: 'results'.](/images/lesson-2/ddgs-error.webp)

The issue I faced today was slightly more interesting. The DuckDuckGo backend of DDGS threw a `DDGSException` about malformed headers. After getting a little frustrated, I switched the backend to Bing; I did not know you could do that. Even with `max_results=200`, I only got about 35 images per search. This is an upper limit, not a guarantee.

```python
from ddgs import DDGS

def search_images(keyword, max_images=200):
    return L(DDGS().images(
        keyword, max_results=max_images, backend='bing'
    )).itemgot('image')
```

I then saw that the `.heic` extension broke the resize operation: Pillow threw `ValueError: unknown file extension: .heic` when trying to save the resized file. It is not that [Pillow](https://pillow.readthedocs.io/) only supports JPEG; it just did not support saving to that extension in my environment. I added the `ext='.jpg'` argument to [resize_images](https://docs.fast.ai/vision.utils.html#resize_images) and used three different search queries per class to get more images.

```python
path = Path('bears')
from time import sleep

types = 'grizzly', 'teddy', 'black'

for b in types:
    dest = path/b
    dest.mkdir(exist_ok=True, parents=True)
    download_images(dest, urls=search_images(f"{b} bear"))
    sleep(10)
    download_images(dest, urls=search_images(f"{b} bear cub"))
    sleep(10)
    download_images(dest, urls=search_images(f"{b} bear mother"))
    sleep(10)
    resize_images(path/b, max_size=400, dest=path/b, ext='.jpg')
```

There were also duplicate images to watch out for. The following checks for unreadable images, not duplicates:

```python
failed = verify_images(get_image_files(path))
failed.map(Path.unlink)
```

Once done, I got the images and went with the standard squish resize instead of padding or random resized crops. I used a [DataBlock](https://docs.fast.ai/data.block.html) with a random 80/20 train/validation split and a pretrained [ResNet-18](https://arxiv.org/abs/1512.03385). Four fine-tuning epochs (after the initial frozen epoch), and then once trained, I opened the cleaner.

```python
bears = DataBlock(
    blocks=(ImageBlock, CategoryBlock),
    get_items=get_image_files,
    splitter=RandomSplitter(valid_pct=0.2, seed=42),
    get_y=parent_label,
    item_tfms=[Resize(192, method='squish')]
)
dls = bears.dataloaders(path)
learn = vision_learner(dls, resnet18, metrics=error_rate)
learn.fine_tune(4)
```

## Data cleaning

You enter the cleaner command and it brings up a manual GUI widget where you can select between labels from the training and validation sets, from the three classes, and you can change the label based on what image belongs where or even remove it. For the teddy bear ones, you find plenty of things that are not teddy bears, and for grizzlies and black bears there were one or two ambiguous photos among the misclassifications. Some of the bear cubs looked like teddy bears.

```python
interp = ClassificationInterpretation.from_learner(learn)
interp.plot_confusion_matrix()
interp.plot_top_losses(5, nrows=1)

cleaner = ImageClassifierCleaner(learn)
cleaner
```

The [confusion matrix](https://docs.fast.ai/interpret.html) shows which classes the model confuses; [ImageClassifierCleaner](https://docs.fast.ai/vision.widgets.html) lets you inspect individual images. Jeremy also uses a pet classifier in the deployment demonstration. You need to run some more commands to actually apply the changes to the files and then train again for the changes to set in.

```python
for idx in cleaner.delete():
    cleaner.fns[idx].unlink()

for idx, cat in cleaner.change():
    shutil.move(str(cleaner.fns[idx]), path/cat)
```

You have cleaned the data, time to train again. Rebuild the dataloaders and train a fresh model:

```python
dls = bears.dataloaders(path)
learn = vision_learner(dls, resnet18, metrics=error_rate)
learn.fine_tune(4)
```

Once done, I got slightly better results. The final validation error rate went from 5.17% to 3.45% (94.83% to 96.55% accuracy). Since I cleaned the dataset and rebuilt the split, this is not a comparison on an untouched test set.

The entire notebook does not need to exist for us to make a web app out of it. We get the most important bit first: the pickle file.

## Hugging Face and emoji pickles

Once done training, you download the pickle file. The pickle file is what will help you with the deployment since we will be using only CPUs here for now. The weights are set and all that needs to be done is serving. [`learn.export()`](https://docs.fast.ai/learner.html#learner.export) serializes the trained learner, including the model, class vocabulary and the transforms needed for inference, not the entire training notebook or dataset.

```python
learn.export('export.pkl')

learn_inf = load_learner('export.pkl')
learn_inf.predict('images/grizzly.jpg')
```

I downloaded the notebook and kept only the relevant sections, and had to get some help getting the UI down as it had Python widgets. Once done, I saved the inference app as [`app.py`](https://huggingface.co/spaces/parakram/bear/blob/main/app.py), set up a virtual environment and installed whatever was needed for a Hugging Face and Gradio deployment using fastai.

Here is the actual app running on my Space:

```python
from fastai.vision.all import *
import gradio as gr

learn = load_learner("export.pkl")
categories = learn.dls.vocab


def classify_image(img):
    pred, idx, probs = learn.predict(PILImage.create(img))
    return dict(zip(categories, map(float, probs)))


demo = gr.Interface(
    fn=classify_image, inputs=gr.Image(type="pil"), outputs=gr.Label(num_top_classes=3)
)

demo.launch()
```

For posterity, here are the equivalent shell commands for setting up the environment and uploading the files. I run [Manjaro Linux](https://manjaro.org/) with [Ghostty](https://ghostty.org/) as my terminal emulator and [Zsh](https://www.zsh.org/) as my shell, so some commands may vary depending on your setup. I use [uv](https://docs.astral.sh/uv/) for Python environments and the [Hugging Face CLI](https://huggingface.co/docs/huggingface_hub/guides/cli) for uploads.

```bash
# In the directory containing app.py and export.pkl
uv venv
source .venv/bin/activate
uv pip install fastai==2.8.12 gradio huggingface_hub

hf auth login

# Upload to an existing Gradio Space
hf upload parakram/bear app.py app.py --repo-type space
hf upload parakram/bear export.pkl export.pkl --repo-type space
hf upload parakram/bear requirements.txt requirements.txt --repo-type space
```

The [requirements.txt](https://huggingface.co/spaces/parakram/bear/blob/main/requirements.txt) in my Space specifies `fastai==2.8.12`. The Gradio SDK version is set in the Space's [README.md](https://huggingface.co/spaces/parakram/bear/blob/main/README.md).

I already have had a Hugging Face account for a while. I even have some dormant Spaces there. The build did not work the first time since there was another compatibility issue; after fixing that in the browser, it took five minutes and worked as intended.

[Try the bear classifier on my Hugging Face Space.](https://huggingface.co/spaces/parakram/bear)

## Conclusion

This lesson was brutally hard for me years ago, even in 2023 when I tried doing the course unsuccessfully. I had to get help from many people to do it; now you can have a good LLM, some sort of an agent or a CLI-dwelling silicon entity, [Codex](https://openai.com/codex/) in my case, help you debug and understand the errors, get a sense of basic things and not let this be a black box.

We learn by getting a better understanding of the things we do, we attach hooks, play around and things become clear. Programming for many is a chicken-and-egg situation where you need to be a programmer to read error logs and debug, and you need to be able to read error logs and debug to be a programmer.

I really suggest people do another pass on this if they are unclear. My blog posts are sometimes haphazard, I am simply trying to post what I can without much of a filter. I would have benefited from a blog like this and if this can help others, then I would feel happy. I still do not understand literally every single line of code right down to the underlying C code, but I get the first layer well enough.

You need momentum to keep going, I never went past doing Lesson 5 by hand. Writing posts is a good way to ensure that others can see what I am doing. I would like to thank the team over at fast.ai, past and present. This is one of the more enjoyable things I have done programming-wise due to the top-down structure. On to [Lesson 3](https://course.fast.ai/Lessons/lesson3.html), where we train a model in Excel and get into the foundations of neural networks.

Excel itself is a functional programming environment, as Simon Peyton Jones has pointed out. GUIs scare me nowadays a lot more than plain TUIs.
