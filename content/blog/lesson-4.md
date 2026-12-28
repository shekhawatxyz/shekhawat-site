+++
date = '2026-12-18T16:15:22+05:30'
draft = true
title = 'Lesson 4 - Natural Language Processing for Normies'
series = "AI Journey"
+++

Hari Om

Lesson 4 is the NLP primer. We train our model to predict the semantic similarity of two words based on their context and the kaggle competition judges us on our pearson correlation coefficient.

The data is in a CSV file where we have the semantic score for each target given the context and anchor. So think of the target as mouse, the context as computing device and the anchor as pointer, in this way, we can get a hold of what is happening. Here this would have a score of 1 since the mouse is a pointer in the world of computing. Had the context been something else, the score would have been zero.

This dataset may or may not have the word mouse or the same context but this is an illustrative way of stating what the thing here is. You have the training set which has the scores and the test one lacks the semantic scores. Once you have a model that is correctly trained on what is, it can give accurate enough answers for the unseen. Those are then compared and we judge the final based on pearson correlation coefficient instead.

# Dataframes

We convert the csv to a pandas dataframe, analyze info about it like unique fields with =object method. There are very few context here, close to 100 and close to 800 anchors. This is not a lot of data. Once seen, we can now get to work. Dataframes allow us to use inbuilt pandas configurations to make number crunching easier and faster due to libs that are written in fast systems languages like C and Rust which have manual memory management.

We make a new column in the data field named input where we load the things we want to crunch in this format of TEXT1: TARGET: and ANCHOR so that the computer knows the stopping points.

# Tokens for all

Like the previous lessons, instead of writing our own NLP lib from scratch, we will call a well made general purpose lightweight, deberta v3 small here. We will fine tune it with our data and let it rip on the test set.

Jeremy also talks about his own work with ULMFiT where the model with RNNs was trained to predict every next word of every single wikipedia article. When done, it was then fine tuned further on the IMDB dataset for movie reviews. The third and final stage, it was used for sentinment analysis instead based on a review. This approach of the next token is different from the masked attention mechanism of the transformers lib. Funny how the current view of the lib is only limited to next tokens even though it has variants in itself.

A token is a unit. We have these libs that already convert words and subwords into numbers. We have a vocabulary where each token is unique and gets a unique numerical value. You can think of ours having dog at 100 and cat at 101. We load the autotokenizer and split the field into these tokens so that they can be crunched by deberta.

We have to use the same tokenizer as the lib we use for training. So if we had used a different lib that made dogs 101 and cats 100, our training would be futile as the lib expects dog at 100 and not at 101.

# Datamaxxing

We can then call upon a huggingface dataset, not to be confused with a pytorch dataset. We use some functional programming wizardry to apply the tokenize black magic spell on it all with batch turned on to utilize sweet sweet parallel processing. The final thing after that is to rename labels to score since that is the input the lib expects from us instead of labels.

# Splits

One of the most important concepts in DL is that of train, validate and test splits. Many times we have a case where the model accidentally starts predicting things we do not want it to. Models have two kinds of problems, underfitting and overfitting. Think o f the graph from the previous lesson where we have a quadratic equation that is represented by 20 points, add a mild amount of noise and it looks slightly scattered. A good prediction would tell us accurately what degree of polynomial the original equation was.

Here if you have a constant, that is a flat line and is clearly underfitting, it seems to not be fitting any of those numbers. Overfitting is the opposite. A degree 10 polynomial might not miss a single dot but if you add another to existing that is slighltly random, it stops fitting and you can see it is only good on what is has seen and poor for the future.

In ML if you have a low train loss and high validation loss then that is overfitting, if you have high loss on both, that is under and if you have low loss on both where both losses lessen, then you are fine. In the rare case where despite the two green flags, you see a high loss for the test split, you are forced to go to scratch and start again.

We usually select the validation split not so randomly. One example of this was the kaggle fisheries competition. The overfitting models had great accuracy but they were predicting the boats instead of the fishes, the test data hid some types of boats that still carried the fishes and that caused the model to break.

Similarly, in the distracted driver competition, some drivers were hidden from the training split as the models were getting the predictions of distracted driving right by identifying drivers as opposed to the actual instances of distracted driving.

# Correlations

The pearson index is from -1 to 1. If the actual is 0.4,0.6,0.8 then predictions like 0.2,0.4,0.6 give you a score of 1. 0.8,0.6,0.4 give you a score of -1. 0 is nearly not much in terms of patterns. This is not the same as the semantic score which is from 1-0 where 1 is high like mouse being a pointer being compared to a pointing device under the computing devices context and 0 would be the same two words but in the cooking label.

These correlations are extremely sensitive to outliers and you need to either remove them or use some transformatoins to combat that. Jeremy shows this via the housing exmaple.

# Trains

And once we have this done, we convert the test data into a dataset with the same transformation too. The learning here is very boilerplate heavy and is not something you need to remember given the api glue nature of the code. You call it for 4 epochs of batch sizes of 128 at a time and then we flatten the actual against the predicted using the reval method.

Then we call the model on the test split and check correlation.
