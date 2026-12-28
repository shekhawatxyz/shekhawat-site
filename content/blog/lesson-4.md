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

You firstly get the CSV file, and make a Pandas dataframe out of it. We write code to do something, here the task is to predict the semantic similarity as mentioned above. Now computers due to being dumb understand numbers. So to get started, we convert the CSV file to this dataframe so that we can perform operations. Now we can inspect the file and check for unique things with the object method and also notice other info about the file. The word mouse and pointer should have 0 as a score if the label is cooking objects. Since a mouse makes your kitchen unhygeinic and a pointer here can be a spoon or a fork you use to point at a piece of fruit.

For something like computing devices, this score should be a 1 since a mouse here is a pointing device. So the idea behind the labels and the scores is context dependent. We have this dataset which already has the numbers for the labels.

# Tokenomics

Tokens are divisions, they can be roughly a third or two thirds of a word and they are units we use in NLP tasks as one word might be too large or small. Some languages like version of chinese do not have discrete and clear startings and beginnings of words like we have in english so we use tokens. There are auto tokenizers, that are specific to each model. It also has a vocabulary which is just an index of the unique tokens in it. So you can imagine our current model has having the token dog and cat as 100 and 101 respectively in its vocabulary.

We import autotokenizer and it does this for us. We need to use the correct autotokenizer so that during the training we get the correct answers. If one model has dogs and cats as 101 and 100 respectively and we run that tokenizer and call the model that instead has dogs at 100 and cats at 101, we will get incorrect results.

We also create a new column here input that has Text1, text2 and anc1. This is done to demarcate where a word begins and ends on a consistent basis as a computer does not have our ideas preloaded.

# Correlation

The metric here being used to judge us is not the score on a dataset where the scores are unknown but the correlation in the scores we produce. Think of person correlation with this simple example. Suppose you get 0.2, 0.4 and 0.6 and the correct answer is 0.4,0.6 and 0.8. This is an index of 1 since the answers are correct in their relation to each other. If instead you get 0.8, 0.6 and 0.4 for 0.4,0.6 and 0.8 then this is a -1 as they are still spaced correctly but in the wrong order.

Jeremy makes us understand this correlation part using other libs which you can safely ignore for now. The loss is not always the metric. Here our metric is not what we are getting the gradients on. If you have something that is flat then the slope there is 0. I forget what and why this was brought up here.

We also flatten the thing. So we use [0][1] here with ravel as the answer produced here gives us a matrix instead of a flat number for all. This is again somethng that is not fully described and I think I will revisit this to be able to word this better.


