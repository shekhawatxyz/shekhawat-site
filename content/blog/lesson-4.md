+++
date = '2026-12-18T16:15:22+05:30'
draft = true
title = 'Lesson 4 - Natural Language Processing for Normies'
series = "AI Journey"
+++

Hari Om

Lesson 4 is where we venture into the library that single handedly made autobots and decepticons cool again, Transformers. We use huggingface transformers, a slightly more lower level and frankly very verbose library to work on the popular US Patent dataset.

We begin with taking the data, I stream it from a public github repo since I do not like fiddling with various cloud environments you get from kaggle or colab. It also makes the notebook more approachable for those who are starting out.

The contest wants us to tell how closely linked a word (called the target here) is to another word (called anchor here) when we take a particular context. You represent this with 1 and 0s. A rating of 1 means that these are near synonyms, 0 being literally no correlation.

Our aim here is to figure what the correlation coefficient here would be for a pair of words based on the label. The dataset gives you a very clear 

# Manufacturing Context

The words mouse and pointer device are 1 and 0 based on the context. If the label is computing devices, then this pair in that label is a 1, but if the label is rodents, then the pair gets a 0. This lesson is slightly more involved. You have to physically read the dataframes and know what they represent and how otherwise you are simply going to waste your time.

You firstly get the CSV file, and make a Pandas dataframe out of it. We write code to do something, here the task is to
