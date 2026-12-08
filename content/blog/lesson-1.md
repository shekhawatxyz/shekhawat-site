+++
date = '2026-12-03'
title = 'Lesson 1'
series = "AI Journey"
tags = ["fast.ai"]
+++

Hari Om!

## Is it a bird? Yes, is the image AI, maybe

The course is top down. We start by getting two images from the internet, one of a bird, one of a tree and then we download and store them in large batches in folders. The images are later cleaned and we load them into DataBlocks. Then we call the vision learner where you fine tune it for three epochs with resnet18.

I first did the course 4 years ago and never finished it, looking back some things stick out. FastAI lib has a lot of higher order functions. In order to do ML properly, you need high level libraries to manage the lower level optimizations which is what FastAI offers on top of Pytorch very well. The only small issues I faced were having to look at the documentation for each library and playing around with them before I ran. I was somewhat hesitant as I do not know how much of an investment is correct upfront in the first lesson and if this deserves as much immediate attention as let's say gaps in fundamental python.

However, the library is delightful, a few lines of code and you got what was in 2022 and still might a state of the art classifier. My next idea was to train it on my own data and that just ended badly. I wanted to have the classifier distinguish between Sharada and Devanagari fonts.

## Shaivism

I am a follower of Trika and it is a spiritual sect that follows Non Dual Shaiv worship, a practice heavy spiritual sect. The Indian subcontinent's most popular language is Hindi which like many descends from a much better language in Sanskrit. Kashmiris and some in the Himalayas used Sharada script for Sanskrit scriptures, instead of Devanagari which is the only font most people here know of today. I tried loading the fonts from ddgs but it would not work.

Searches for Sharada font would bring up images of actresses and ads, not the actual data and the actual data it turns out requires a lot more tinkering than what I can musted with the first lesson's objectives. So naturally I asked a language model for suggestions for what I could do instead that would help me train the thing on something important.

## AI vs real images

I was suggested to use AI generated images and see if my classifier could discern between real and fake ones. Now the first problem I had was that of using ddgs. The lecture in order to simplify the data parts uses ddgs library to get images since all other parts are far more involved. So now I had to get a huggingface library and dataset, use streaming, have a small batch size so as to not wait a long time to train and do a lot of glueing of things.

Once that was done, the next thing that bit me was the Python in it. I have not used that lib and rabbitholed into it pretty hard. I did get a better idea of iterators and generators in Python but this took a little while, as you can see from the code comparisons.

## Not so state of the art results

And I got 55 percent the first time, 400 images in total, 3 epochs, 5 percent better than a coinflip. Upped the amount to 800, accuracy went up by 10 more percent roughly. I finally made it 4000 images and it was close to 75 percent. The state of the art is close to 99. something.

How would I redo it if I had to redo it? Not sure, I learnt a lot and have not written as much code by hand as I want in the past few years. Also I write each line of code here by hand. You cannot be a good programmer if you make your codebase a total blackbox and unless you are really good and experienced, you should write and understand such code by hand.

Back to the experiment, it also made clear that there hard limitations to some experiments, my model did overfit but I presume it could have eeked out better performance had I had my own GPU.

## Resources and GPUs

I use kaggle, it has a generous free tier of 30 hours of GPU usage. I turn my GPU on at the very end, until then, I write and debug with just the unlimited CPU and I am fine with that for now. Lesson 2 should not take as much time.

I will also state that modern LLMs and their integrations have made this journey a lot smoother. While I should read documentation, having an LLM help me figure that part out how to get unstuck. I would get myself quizzed on each roadblock and that is kinda how I got stuck with iterators since load datasets is not exactly a normal dict.

## Conclusions

4 years ago I was scared to code frankly, even though I did finish uni with a bachelor's in CS. It is astounding how many of the practices that were used then in deep learning and nowhere else are very common. Every programmer, good or bad is aware of fine tuning now and how it works due to the explosion of LLMs. The negative is the Kaggle availability, colab is basically useless for free GPU stuff.

This was just a notebook, my blog will probably be read by 0 people who actually do AI stuff as their job but I want to document my journey. Chris Olah's blog is still used by many to understand things he wrote about and I should try the same.

I also sent my very first Open Source PR where I simply updated a dependency, not a real pr but if Jeremy and co accept it, I would be a proud Open Source contributor. Jk jk lol. Anyway, time for the second lesson. I will add more images and code snippets to this so that the blog entry reads more coherently.
### Notebooks

- [Course notebook — my working copy](https://github.com/shekhawatxyz/fastai-2022/blob/master/part1/00-is-it-a-bird-creating-a-model-from-your-own-data.ipynb)
- [Clean notebook — prepared for a fresh run](https://github.com/shekhawatxyz/fastai-2022/blob/master/part1/clean/00-is-it-a-bird-creating-a-model-from-your-own-data.ipynb)
- [My existing bird-classifier experiment](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson01-bird-classifier.ipynb)

I'll update the writing after I've reproduced the work and have something of my own to say about it.
