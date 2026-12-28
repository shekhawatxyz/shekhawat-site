+++
date = '2026-12-18T16:15:22+05:30'
draft = false
description = "Fine-tuning DeBERTa for patent phrase matching, picking a validation set and figuring out what Pearson actually measures."
title = 'fast.ai Lesson 4: Natural Language Processing for Normies'
social_image = "/images/lesson-4/ulmfit.jpg"
social_image_alt = "ULMFiT from WikiText-103 to IMDb language modelling and sentiment classification"
series = "AI Journey"
+++

Hari Om

Lesson 4 is the NLP primer. We train our model to predict the semantic similarity of two words or phrases based on their context and the [Kaggle competition](https://www.kaggle.com/competitions/us-patent-phrase-to-phrase-matching/) judges us on our Pearson correlation coefficient.

The data is in a CSV file where we have the semantic similarity score for each target given the context (a patent classification code) and anchor. So think of the target as mouse, the context as computing devices and the anchor as pointing device. Here this would have a high score since the mouse is a pointing device in the world of computing. Had the context been rodents, the score would have been closer to zero.

This dataset may or may not have the word mouse or the same context but you get the idea. The scores are 0, 0.25, 0.5, 0.75 and 1 in increasing order of similarity. You have the training set which has the scores and the test one which lacks them. Once you have a model that is correctly trained on what is seen, it can give accurate enough answers for the unseen. Those are then compared against the actual scores and we are judged on the Pearson correlation coefficient.

## Dataframes

We convert the CSV to a pandas DataFrame and analyse info about it like unique values with the `describe(include='object')` method. There are only 106 contexts and 733 unique anchors across 36,473 rows. Given the repetition and the length of each phrase, this is not a lot of language data. The code snippets below use the setup from [my notebook](#notebooks-and-resources), which downloads the two CSVs from a [public mirror](https://github.com/skszymon20/patents_nlp/tree/main/data).

```python
import pandas as pd

df = pd.read_csv(path/'train.csv')
df.describe(include='object')
```

We make a new column in the DataFrame named `input` where we load the things we want to crunch.

```python
df['input'] = 'TEXT1: ' + df.context + '; TEXT2: ' + df.target + '; ANC1: ' + df.anchor
```

This is so that the computer knows the stopping points of each field. The names themselves are arbitrary. Pandas allows for broadcasting so we can concatenate these strings across entire columns in one go.

## Tokens for all

Like the previous lessons, instead of writing our own NLP lib from scratch, we will call upon a well-made general-purpose pretrained model, [DeBERTa-v3-small](https://huggingface.co/microsoft/deberta-v3-small) here. We will fine-tune it with our data and let it rip on the test set. We start with the small one so that we can experiment faster.

Jeremy also talks about his own work with [ULMFiT](https://arxiv.org/abs/1801.06146) where the model using RNNs was trained to predict the next word on WikiText-103, a collection of Wikipedia articles. When done, it was then fine-tuned further on the IMDb dataset for movie reviews, still predicting the next word. Neither requires manual labelling since the answer is already in the text. In the third and final stage, the head was swapped out and it was fine-tuned for sentiment analysis instead based on a review.

![ULMFiT from WikiText-103 to IMDb language modelling and sentiment classification.](/images/lesson-4/ulmfit.jpg)

*[Jeremy explaining ULMFiT in Lesson 4](https://www.youtube.com/watch?v=toUgBQv1BT8&t=301s). Slide via [Jelani Woods’ notes](https://medium.com/@jelaniwoods/fastai-lesson-4-notes-nlp-16f347c01179).*

This approach of predicting the next word is different from the masked language modelling Jeremy describes where you randomly nuke words and have the model predict them. Funny how much of the current discourse around Transformers is limited to predicting the next token even though we have variants.

A token is a unit of text. It can be a word, a subword or even punctuation. Some languages like Chinese do not have the clearly space-separated words we have in English. Having every possible word in our vocabulary would also take up a lot of memory and require a lot of training data.

We have these libs that already convert words and subwords into numbers. We have a vocabulary where each token is unique and gets a unique numerical value. You can think of ours having dog at 100 and cat at 101.

```python
from transformers import AutoTokenizer, AutoModelForSequenceClassification

model_nm = 'microsoft/deberta-v3-small'
tokz = AutoTokenizer.from_pretrained(model_nm)
```

We load the AutoTokenizer and split the field into these tokens so that they can be crunched by DeBERTa. The splitting is called tokenization and the conversion to numbers is called numericalization.

We have to use the same tokenizer as the one used to pretrain our model. So if we had used a different tokenizer that made dog 101 and cat 100, we would mess things up as the model expects dog at 100 and not at 101.

## Datamaxxing

We can then convert our DataFrame into a Hugging Face Dataset, not to be confused with a PyTorch Dataset.

```python
from datasets import Dataset

ds = Dataset.from_pandas(df)

def tok_func(x):
    return tokz(x["input"])

tok_ds = ds.map(tok_func, batched=True)
tok_ds = tok_ds.rename_columns({'score':'labels'})
```

We use some functional programming wizardry to apply the tokenization black magic spell on the entire `input` column with batching turned on to utilize sweet sweet parallel processing. This adds columns like `input_ids` and `attention_mask` while retaining the original ones. The final thing after that is to rename `score` to `labels` since that is what the lib expects from us.

## Splits

One of the most important concepts in DL is that of train, validation and test splits. Many times we have a case where the model accidentally starts predicting things we do not want it to.

Two problems models have are underfitting and overfitting. Think of the graph from the [previous lesson](/blog/lesson-3/) where we have a quadratic equation that is represented by 20 points. Add a mild amount of noise and it looks slightly scattered. A good fit would get us close to the original quadratic.

Here if you have a first-degree polynomial, that is a straight line and is clearly underfitting. It seems to not be fitting those numbers very well. Overfitting is the opposite. The degree 10 polynomial fits the noise too. Look at what it does towards the ends.

![A straight line misses the curvature in the 20 noisy observations.](/images/lesson-4/84.png)

![The degree 10 polynomial bends sharply near both ends.](/images/lesson-4/86.png)

![The fitted quadratic in red comes close to the original in blue.](/images/lesson-4/88.png)

Underfitting is easier to spot since you can see it on the training data itself. To spot overfitting, we hold back some of the labelled data for validation.

Low training loss and high validation loss suggest overfitting. High loss on both suggests underfitting. If both are low, you are probably fine.

Now say you try two models a day for three months. You have tried 180 models and might have gotten lucky with one of them on the validation set. You have now managed to overfit the validation set itself. Hence the test split and also why Kaggle has a public and a private leaderboard. In the unfortunate case where despite the two green flags, you see a high loss on the test split, you are forced to start from scratch again.

We usually select the validation split not so randomly. If you were predicting future sales, you would cut off the last few weeks and see how well you predict those.

One example of this was the Kaggle fisheries competition. Some models had great apparent accuracy but they were identifying the fish based on the boats since certain boats tended to catch certain fish. So you’d want to hold back entire boats for validation, just as Kaggle did for the test set.

Similarly, in the distracted driver competition, some drivers were hidden from the training split so that the models could not get away with predicting distracted driving by identifying drivers as opposed to the actual instances of distracted driving.

```python
dds = tok_ds.train_test_split(0.25, seed=42)
```

Here Jeremy uses a random split for simplicity. We hold back 25 percent for validation and use a seed so that we get the same split every time. Hugging Face calls the validation split `test` which is slightly confusing since we have an actual test dataset as well.

## Correlations

The Pearson correlation coefficient is from -1 to 1. If the actual scores are 0.4, 0.6, 0.8 then predictions like 0.2, 0.4, 0.6 give you a score of 1 despite every single prediction being wrong. 0.8, 0.6, 0.4 give you a score of -1. 0 means no linear correlation. This is different from the semantic similarity score which is from 0 to 1 for each pair of phrases.

These correlations are extremely sensitive to outliers. Jeremy shows this via the California Housing example where removing some seven data points takes the correlation between median income and average rooms per household from 0.43 to 0.68.

```python
show_corr(housing, 'MedInc', 'AveRooms')
```

![Median income against average rooms per household, with outliers and a correlation of 0.43.](/images/lesson-4/109.png)

```python
subset = housing[housing.AveRooms < 15]
show_corr(subset, 'MedInc', 'AveRooms')
```

![After excluding districts averaging 15 or more rooms per household, the correlation rises to 0.68.](/images/lesson-4/111.png)

You should investigate why these outliers exist before you go about nuking them.

The loss is not always the metric. Say your model goes from being 10 percent confident that a cat is a cat to 40 percent confident. At a 50 percent cutoff the accuracy stays the same despite the improvement. You have a flat line and the slope there is zero. Not particularly useful for gradient descent.

Here we use mean squared error to calculate our gradients and Pearson correlation to judge ourselves. Jeremy also mentions [Goodhart's law](https://www.youtube.com/watch?v=toUgBQv1BT8&t=3784s) here. When a measure becomes a target, it ceases to be a good measure.

```python
import numpy as np

def corr(x,y):
    return np.corrcoef(x,y)[0][1]

def corr_d(eval_pred):
    return {'pearson': corr(eval_pred.predictions.ravel(),
                            eval_pred.label_ids.ravel())}
```

We flatten the actual and predicted validation scores using the `ravel()` method. We now have two arrays of 9,119 numbers each. `np.corrcoef()` gives us a 2×2 matrix since it compares both arrays against themselves and each other. We grab `[0][1]` since we only care about the correlation between the two. `[1][0]` would give us the same thing.

This gives us a single number for all 9,119 rows which we return in a dictionary so the Trainer knows what to call it.

## Trains

And once we have this done, we convert the test data into a Dataset with the same transformations too.

```python
eval_df = pd.read_csv(path/'test.csv')
eval_df['input'] = 'TEXT1: ' + eval_df.context + '; TEXT2: ' + eval_df.target + '; ANC1: ' + eval_df.anchor
eval_ds = Dataset.from_pandas(eval_df).map(tok_func, batched=True)
```

The training here is very boilerplate heavy and much of it is not something you need to remember given the API glue nature of the code. The Hugging Face equivalent of a fast.ai Learner is a Trainer.

```python
from transformers import TrainingArguments, Trainer
import torch

bs = 128
epochs = 4
lr = 8e-5

args = TrainingArguments('outputs', learning_rate=lr, warmup_steps=0.1,
    lr_scheduler_type='cosine', fp16=torch.cuda.is_available(),
    eval_strategy="epoch", per_device_train_batch_size=bs,
    per_device_eval_batch_size=bs*2, num_train_epochs=epochs,
    weight_decay=0.01, report_to='none')
```

You call it for 4 epochs with a batch size of 128 and a learning rate of 0.00008. Batching lets the GPU crunch multiple rows in parallel. Make the batch too big and you run out of memory.

```python
model = AutoModelForSequenceClassification.from_pretrained(
    model_nm, num_labels=1, dtype=torch.float32
)

trainer = Trainer(model, args, train_dataset=dds['train'],
                  eval_dataset=dds['test'],
                  processing_class=tokz, compute_metrics=corr_d)
```

Despite the name, `num_labels=1` makes this a regression problem here. So despite having five discrete scores in our dataset, we can predict continuous values like 0.63.

```python
trainer.train()
```

We update our weights after each training batch and calculate the Pearson correlation on the validation set after each epoch.

| Epoch | Validation loss | Pearson |
|---|---:|---:|
| 1 | 0.024215 | 0.801250 |
| 2 | 0.023989 | 0.822677 |
| 3 | 0.021785 | 0.834293 |
| 4 | 0.022368 | 0.834876 |

I got a Pearson correlation of 0.801250 after the very first epoch. Pretty neat given how little language data we had to work with. This is where the pretraining comes in handy. Also notice how my validation loss went up in the last epoch and my Pearson score got better anyway.

Then we call the model on the actual test split.

```python
preds = trainer.predict(eval_ds).predictions.astype(float).ravel()
preds
```

Since we are doing regression, we can get predictions below 0 and above 1. We use `np.clip()` to cap these within the valid range. The 0 and 1 are broadcast across the entire array.

```python
preds = np.clip(preds, 0, 1)
```

We finally put the IDs and predicted scores in a CSV and leave it to Kaggle to check the correlation.

```python
submission = Dataset.from_dict({'id': eval_ds['id'], 'score': preds})
submission.to_csv('submission.csv', index=False)
```

The funny thing is I spent all this time telling you why you should be careful with random splits and then went ahead and used one myself. We have 733 unique anchors across 36,473 rows. How much of that 0.834876 would hold up if I kept entire anchors out of the training set? If I wanted to know how well this thing did on anchors it had never seen, that’s the split I’d try next.

## Notebooks and resources

My notebook might have an nbdev issue. If it gives you trouble, try Jeremy’s original. For those of you following along with the older lessons, [fastship](https://ship.fast.ai/blog/introducing-fastship.html) has since succeeded nbdev. You don’t need either to run the code here.

- [My notebook on GitHub](https://github.com/shekhawatxyz/fastai-2022/blob/master/getting-started-with-nlp-for-absolute-beginners.ipynb) · [Open in Colab](https://colab.research.google.com/github/shekhawatxyz/fastai-2022/blob/master/getting-started-with-nlp-for-absolute-beginners.ipynb)
- [Jeremy's original notebook](https://www.kaggle.com/code/jhoward/getting-started-with-nlp-for-absolute-beginners)
- [Lesson 4 lecture](https://www.youtube.com/watch?v=toUgBQv1BT8) · [Course notes](https://course.fast.ai/Lessons/lesson4.html)
- [U.S. Patent Phrase to Phrase Matching](https://www.kaggle.com/competitions/us-patent-phrase-to-phrase-matching/)
- [Rachel Thomas on creating a good validation set](https://www.fast.ai/2017/11/13/validation-sets/)
