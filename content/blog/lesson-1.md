+++
date = '2026-12-03'
lastmod = '2026-12-09'
title = "fast.ai Lesson 1: Is it a bird, is it a plane, is it an AI-generated image or not, maybe?"
description = "From classifying birds and forests to detecting AI-generated images with ResNet-18."
social_image = "/images/lesson-1/openfake-batch.png"
social_image_alt = "Six examples from the OpenFake training batch with real or fake labels."
series = "AI Journey"
tags = ["fast.ai"]

[feature_image]
small = "/images/lesson-1/openfake-batch-360.webp"
small_width = 360
large = "/images/lesson-1/openfake-batch-717.webp"
width = 717
height = 499
+++

Hari Om!

I am following [Jeremy Howard's 2022 lectures](https://course.fast.ai/Lessons/lesson1.html) for now since I ran into dependency issues with [fastbook](https://github.com/fastai/fastbook).

- [Watch Lesson 1 on YouTube](https://www.youtube.com/watch?v=8SF_h3xF3cE)
- [My latest experiment — real vs. fake image classifier](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson01-fake-vs-real-classifier.ipynb)

## Starting with birds and forests

The [course](https://course.fast.ai/) is top-down. We start by getting images of birds and forests from the internet and then download and store them in large batches in folders. The images are later cleaned and we load them into a `DataBlock`. Then we call `vision_learner`, where we fine-tune a pretrained ResNet-18 for 3 epochs.

The search function is quite small:

```python
from ddgs import DDGS
from fastcore.all import *

def search_images(keywords, max_images=200):
    return L(DDGS().images(
        keywords, max_results=max_images
    )).itemgot('image')
```

One thing that sticks out is the number of higher-order functions in [fastai](https://docs.fast.ai/) and [fastcore](https://fastcore.fast.ai/). For example, in `failed.map(Path.unlink)` we pass a function as an argument and apply it to each failed image. In `DataBlock`, we also pass functions like `get_image_files` and `parent_label`.

```python
failed = verify_images(get_image_files(path))
failed.map(Path.unlink)
```

```python
dls = DataBlock(
    blocks=(ImageBlock, CategoryBlock),
    get_items=get_image_files,
    splitter=RandomSplitter(valid_pct=0.2, seed=42),
    get_y=parent_label,
    item_tfms=[Resize(192, method='squish')]
).dataloaders(path)

dls.show_batch(max_n=6)
```

![Bird and forest images from my notebook's training batch](/images/lesson-1/bird-batch.png)

*The bird-versus-forest batch from my own notebook.*

```python
learn = vision_learner(dls, resnet18, metrics=error_rate)
learn.fine_tune(3)
```

I first did the course 4 years ago and never finished it. Looking back, some things stick out. The fastai lib has a lot of higher-order functions. In order to do ML properly, you need high-level libraries to manage the lower-level optimisations, which is what fastai offers on top of [PyTorch](https://pytorch.org/) very well. The only small issues I faced were having to look at the documentation for each library and playing around with them before I ran the code. I was somewhat hesitant as I do not know how much of an investment is correct upfront in the first lesson and if this deserves as much immediate attention as, let's say, gaps in fundamental Python.

However, the library is delightful, a few lines of code and you got a classifier with 96.875% validation accuracy in my bird-versus-forest run. My next idea was to train it on my own data and that just ended badly. I wanted to have the classifier distinguish between Sharada and Devanagari scripts.

## Shaivism

I am a follower of Trika, a practice-heavy spiritual tradition of non-dual Shaivism. The Indian subcontinent's most widely spoken language is Hindi, which descends from earlier Indo-Aryan languages; I think Sanskrit is a much better language. Kashmiris and some in the Himalayas used the Sharada script for Sanskrit scriptures, instead of Devanagari, which is the script most people here know of today. I tried getting images of the scripts from `ddgs` but it would not work.

![Sanskrit manuscript in Sharada script, written on birch bark](https://upload.wikimedia.org/wikipedia/commons/b/b2/Kashmir_Sharada_MS.jpg)

*Sharada (Śāradā): a Kashmiri birch-bark manuscript containing Shaiva ritual texts, probably from the 17th or 18th century. [Source: Wikimedia Commons, public domain](https://commons.wikimedia.org/wiki/File:Kashmir_Sharada_MS.jpg).*

![Sanskrit Rigveda manuscript written in Devanagari script](https://thumb.wikimedia.org/wikipedia/commons/thumb/9/96/1500-1200_BCE%2C_Rigveda_manuscript_page_sample_v%2C_Sanskrit%2C_Devanagari.jpg/960px-1500-1200_BCE%2C_Rigveda_manuscript_page_sample_v%2C_Sanskrit%2C_Devanagari.jpg)

*Devanagari: a manuscript of the Rigveda. Photo: [Ms Sarah Welch, Wikimedia Commons](https://commons.wikimedia.org/wiki/File:1500-1200_BCE,_Rigveda_manuscript_page_sample_v,_Sanskrit,_Devanagari.jpg), [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), displayed at reduced resolution. These two manuscript images are illustrative, not from my training data.*

Searches for Sharada script would bring up images of actresses and ads, not the actual data, and the actual data, it turns out, requires a lot more tinkering than what I could muster given the first lesson's objectives. So naturally I asked a language model for suggestions for what I could do instead that would help me train the thing on something important.

## AI vs real images

I was advised to use AI-generated images and see if my classifier could discern between real and fake ones. Now the first problem I had was that of using `ddgs`. The lecture, in order to simplify the data parts, uses an image search function (I use the [ddgs library](https://github.com/deedy5/ddgs)) to get images since all the other parts are far more involved. So now I had to get the [Hugging Face Datasets library](https://huggingface.co/docs/datasets/) and the [OpenFake dataset](https://huggingface.co/datasets/ComplexDataLab/OpenFake), use streaming, limit the number of images so as not to wait a long time to train, and do a lot of gluing of things.

### From image search to a streaming dataset

Here is how I loaded OpenFake's core dataset using streaming:

```python
from datasets import load_dataset

ds = load_dataset(
    "ComplexDataLab/OpenFake",
    "core",
    revision="v2.0",
    streaming=True,
)
print(type(ds))
```

Once that was done, the next thing that bit me was the Python in it. I had not used that lib and rabbitholed into it pretty hard. I did get a better idea of iterators and generators in Python but this took a little while, as you can see from the code comparisons.

```python
row = next(iter(ds['train']))
for key, value in row.items():
    print(key, type(value))
```

![A synthetic image from the OpenFake dataset displayed in the notebook](/images/lesson-1/openfake-example.jpg)

*The first streamed image in my notebook, labelled `fake`.*

This is the bit I had to write for getting the images into the folders. I had to keep a count for each class, do the resizing and save the images. The image column gives me a [Pillow](https://pillow.readthedocs.io/) image and I convert it to RGB before using `thumbnail` to resize it to fit within 512 by 512 pixels, keeping the aspect ratio.

```python
from datasets import load_dataset
from pathlib import Path

root = Path("openfake_small")

limits = {
    "train": 2000,
    "validation": 50
}

for split, limit in limits.items():
    ds = load_dataset(
        "ComplexDataLab/OpenFake",
        "core",
        split=split,
        revision="v2.0",
        streaming=True
    ).select_columns(["image", "label", "model"])

    counts = {"real": 0, "fake": 0}

    for row in ds:
        label = row["label"]

        if label not in counts or counts[label] >= limit:
            continue

        img = row["image"].convert("RGB")
        img.thumbnail((512, 512))

        dest = root / split / label
        dest.mkdir(parents=True, exist_ok=True)

        img.save(dest / f"{counts[label]:04}.jpg", quality=90)
        counts[label] += 1

        if all(n == limit for n in counts.values()):
            break

    print(split, counts)
```

I ended up with 4,000 training images (2,000 per class) and 100 validation images (50 per class). All 4,100 images passed `verify_images`.

After all that gluing, I could use the same fastai stuff again. I used `GrandparentSplitter` here since OpenFake already has train and validation splits and I have them in separate folders.

```python
dls = DataBlock(
    blocks=(ImageBlock, CategoryBlock),
    get_items=get_image_files,
    splitter=GrandparentSplitter(
        train_name="train",
        valid_name="validation"
    ),
    get_y=parent_label,
    item_tfms=Resize(192, method='squish')
).dataloaders(root, bs=32)

dls.show_batch(max_n=6)
```

![Six real and fake images from the OpenFake training batch](/images/lesson-1/openfake-batch.png)

*The real-versus-fake training batch. The input tensor shape was `[32, 3, 192, 192]`.*

## Not-so-state-of-the-art results

And I got 55% the first time, 400 training images in total, 3 epochs, 5 percentage points better than a coin flip. Upped the amount to 800, accuracy went up by 10 more percentage points roughly. I finally made it 4,000 training images and got **73% validation accuracy**.

```python
learn = vision_learner(dls, resnet18, metrics=error_rate)
learn.fine_tune(5)
```

| Training images (approx.) | Validation accuracy |
| ---: | ---: |
| 400 | ~55% |
| 800 | ~65% |
| 4,000 | 73% |

The earlier runs are what I remember, the final run is in the notebook. Tesla T4, ResNet-18 and 5 fine-tuning epochs after the initial frozen epoch.

| Epoch | Training loss | Validation loss | Validation accuracy |
| ---: | ---: | ---: | ---: |
| 1 | 0.7102 | 0.6994 | 70% |
| 2 | 0.4723 | 0.8036 | 67% |
| 3 | 0.1990 | 0.9311 | 72% |
| 4 | 0.0859 | 1.1742 | 71% |
| 5 | 0.0442 | 1.1074 | 73% |

```python
interp = ClassificationInterpretation.from_learner(learn)
interp.plot_confusion_matrix()
```

![Confusion matrix for the actual final OpenFake classifier](/images/lesson-1/openfake-confusion-matrix.png)

*Confusion matrix on the 100-image validation split.*

### How does that compare with published results?

The [OpenFake paper](https://arxiv.org/html/2509.09495v2) reports an F1 score of **99.2%** on its benchmark using a SwinV2-Small detector (Table 3). On its separate, curated social-media test set, the same detector achieved 96.2% accuracy and 85.7% F1 (Table 4).

| Model and evaluation | Reported result |
| --- | --- |
| My ResNet-18 — 100-image validation subset | 73% accuracy |
| OpenFake SwinV2-Small — published benchmark | 99.2% F1 |
| OpenFake SwinV2-Small — in-the-wild test | 96.2% accuracy; 85.7% F1 |

My run uses a much smaller subset and a different evaluation split, and F1 and accuracy are different metrics. So I cannot really compare the two directly, but it gives me some idea of how much better the published classifier is.

How would I redo it if I had to redo it? Not sure, I learnt a lot and have not written as much code by hand as I wanted to in the past few years. Also, I write each line of code here by hand. You cannot be a good programmer if you make your codebase a total black box, and unless you are really good and experienced, you should write and understand such code by hand.

Back to the experiment, it also made clear that there are hard limitations to some experiments. My model did overfit (training loss kept going down while validation loss went up), but I presume I could have eked out better performance had I had my own GPU.

## Resources and GPUs

I use [Kaggle](https://www.kaggle.com/), it has a generous free tier of around 30 GPU hours per week. I turn my GPU on at the very end; until then, I write and debug with just the CPU and I am fine with that for now. Lesson 2 should not take as much time.

I will also state that modern LLMs and their integrations have made this journey a lot smoother. While I should read documentation, having an LLM help me figure out how to get unstuck is useful. I would get myself quizzed on each roadblock and that is kinda how I got stuck with iterators since the streaming dataset returned by `load_dataset` is not exactly a normal dict.

## Conclusions

4 years ago I was scared to code frankly, even though I did finish uni with a bachelor's in CS. It is astounding how many of the practices that were used then in deep learning and nowhere else are now very common. Every programmer, good or bad, is aware of fine-tuning now and how it works due to the explosion of LLMs. The negative is GPU availability, [Colab](https://colab.research.google.com/) is basically useless for free GPU stuff.

This was just a notebook, my blog will probably be read by 0 people who actually do AI stuff as their job but I want to document my journey. [Chris Olah's blog](https://colah.github.io/) is still used by many to understand things he wrote about and I should try the same.

I also sent my very first [open-source PR](https://github.com/fastai/fastbook/pull/718) where I simply updated the code for a newer dependency, not a real PR but if Jeremy and co. accept it, I would be a proud open-source contributor. Jk jk lol. Anyway, time for the second lesson.

## Notebooks

- **[My real-versus-fake classifier — latest notebook, with outputs](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson01-fake-vs-real-classifier.ipynb)** — the 4,000-image experiment. [Exact commit for the results above](https://github.com/shekhawatxyz/fastai-2022/blob/57c6b2e0af527197659332debc3a4feed76f039d/experiments/lesson01-fake-vs-real-classifier.ipynb).
- [My bird-versus-forest classifier — with outputs](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson01-bird-classifier.ipynb)
- [Course notebook — my working copy](https://github.com/shekhawatxyz/fastai-2022/blob/master/part1/00-is-it-a-bird-creating-a-model-from-your-own-data.ipynb)
- [Clean course notebook — optional fresh-run copy](https://github.com/shekhawatxyz/fastai-2022/blob/master/part1/clean/00-is-it-a-bird-creating-a-model-from-your-own-data.ipynb)
