+++
date = '2026-12-09T18:12:00+05:30'
draft = true
title = 'Lesson 2 Bearing the burden of Free GPUs'
series = "AI Journey"
+++

Hari Om!

This is a loose account of the second lesson of the 2022 fast.ai video lecture series. Here the main aim is to put our model into production. We train a model to classify images, that takes up a lot of gpu usage and then we also want this to work for people. Most people who would use your web app or if you are a good programmer, native app would simply not have the gpu resources and you also do not need them.

What happens is that once the model is done training, the smaller ones like this image classification one, can be run on simple CPUs as all the heavy lifting of weight manipulation has already been done by us. In this lesson Jeremy uses gradio and huggingface for simple free deployments. The good part about current day is that LLMs are great for total noobs and you can have them guide you to a successful deployment and you can learn each and every command they use which would make you a better programmer.

## GPU for the poor

I was using kaggle up until now since my machine despite having 32 gigs of ram lacks a GPU. Colab barely works and today, I was queed at number 1876 on kaggle. I somehow lucked into getting one at colab. 

I signed up for saturn labs, lightning etc, Saturn apparently has 150 hours a week of free GPU compute and also promises persistance which colab does not. If you are in my situation, please debug and do your code rewrites with the gpu off and only ever use it for the last step. These experiments take longer than you expect the time you need the gpu for is at most a few minutes for the sorta things we are doing here.

I will post about newer free no credit card needed, replenishing quota notebook providers with GPUs soon.

## Mama Bear

I did not get any new data for this lesson, it is very close to the first lesson, or rather it can be seen as a continuation of the first lesson. You train and then you deploy and serve. I stuck with the simple bear classifier and faced some depreciation issues which are common, I bring them up to tell others who are completely green to programming that these are normal things that you should not worry about. Python has good error messages and you should read and try to upgrade the deprecated package.

The issue I faced today was slightly more interesting. I was using the ddgs api and it would only return 35 images for grizzly bears despite me setting 200 as the max. After getting a little frustrated, I just switched the backend to bing, did not know you could do that and then saw the heic format which broke the thing since this only supports jpg. I then had to add the jpg ext thing and then I needed to remove the duplicates.

Once done, I got the images, I went with the standard squish resize instead of padding or randomresizing. 4 epochs and then once trained, I opened the cleaner.

## Data cleaning

You enter the cleaner command it brings up a manual gui widget where you can select between labels from the train and test set, from the three classes, and you can change based on what image belongs where or even remove them. For the teddy bear ones, you find plenty of not teddy bears and for grizzlies and black bears there were one or two ambious photos on the confusion matrix and that was due to the bear cubs looking like teddy bears.

I do not remember but I think Jeremy ended up using the pets dataset instead of the bears and you need to run some more commands and then train again for the changes to set in. You have cleaned the data, time to train again. Once done, you get slightly better results.

The entire notebook does not need to exist for us to make a web app out of it. We get the most important bit first. The pickle file.

## Huggingface and emoji pickles

Once done training, you download the pickle file. The pickle file is what will help you with the deployment since we will be using only CPUs here for now. The weights are set and all that needs to be done is serving.

I downloaded the notebook in a way where I only have the relevant sections and had to get some help getting the UI down as it has pythong widgets. Once done, I saved it as app.py, setup a venv and installed whatever was needed for a huggingface, gradio deployment using fastai, I will provide the shell commands I used for posterity.

I already have had a huggingface account for a while. I even have some dormant spaces there. The build did not work the first time since there was another depreciaton error, after fixing that on the browswer, it took 5 minutes and worked as intended.

## Conclusion

This lesson was brutally hard for me years ago, even in 2023 when I tried doing the course unsucessfully, I had to get help form many people to do it, now you can have a good llm, some sort of an agent or a cli dwelling silicon entity, codex in my case, help you debug and understand the errors, get a sense of basic things and not let this be a black box.

We learn by getting a better understanding of the things we do, we attach hooks, play around and things become clear. Programming for many is a chicken and egg situation where you need to be a programmer to read error logs and debug and you need to be able to read error logs and debug to be a programmer.

I really suggest people do another pass on this if they are unclear. My blog posts are sometimes haphazard, I am simply trying to post what I can without much of a filter. I would have benefitted from a blog like this and if this can help others, then I would feel happy. I still do not understand literally every single line of code right down to how it is compiled in C, but I get the first layer well enough.

You need momentum to keep going, I never went past doing lesson 5 by hand. Writing posts is a good way to ensure that others can see what I am doing. I would like to thank the team over at fast.ai, past and present. This is one of the more things I have done programming wise due to the top down structure. On to lesson 3, where we train a Neural Net on Excel.

Excel, Simon Peyton Jones jokingly called it a functional language. GUIs scare me nowadays a lot more than plain TUIs.
