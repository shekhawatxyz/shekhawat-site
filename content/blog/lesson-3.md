+++
date = '2026-12-15T17:16:25+05:30'
lastmod = '2026-12-15'
draft = true
title = 'fast.ai Lesson 3: Neurotypical Gradient Descent'
description = "Working through gradient descent, ReLUs and the Titanic spreadsheet in fast.ai Lesson 3, and recreating the lesson from scratch."
social_image = "/images/lesson-3/gradient-descent.webp"
social_image_alt = "A quadratic fitted to noisy data before and after five gradient descent updates."
series = "AI Journey"
tags = ["fast.ai"]
+++

Lesson 3 was substantially meatier than lessons 1 and 2 combined. 1 and 2 were mostly about using very high-level APIs to get a quick image classifier trained and deployed. [Lesson 3](https://course.fast.ai/Lessons/lesson3.html) is where you start diving deeper into how a neural network works. Jeremy opens up one of the models we had trained and shows us the tensors of parameters. Where did all those numbers come from?

We have a basic equation, let us say, 3x² + 2x + 1. Now we plot this in an interval. After that is done, we add some random noise to its output. We set the random seed so that we can reproduce the experiment. During this lesson, setting the seed is what helped me catch a bunch of the silly errors I committed.

```python
import torch
import numpy as np
from functools import partial
from numpy.random import normal

def quad(a, b, c, x): return a*x**2 + b*x + c

def mk_quad(a, b, c):
    return partial(quad, a, b, c)

f = mk_quad(3, 2, 1)

np.random.seed(42)

def noise(x, scale):
    return torch.as_tensor(normal(scale=scale, size=x.shape), dtype=x.dtype, device=x.device)

def add_noise(x, mult, add):
    return x * (1 + noise(x, mult)) + noise(x, add)

x = torch.linspace(-2, 2, steps=20)[:, None]
y = add_noise(f(x), 0.3, 1.5)
```

![The quadratic 3x² + 2x + 1 and its noisy observations.](/images/lesson-3/quadratic-noise.webp)

*The underlying quadratic and the noisy observations, recreated using my notebook's seed and noise function.*

Now once you have the noisy data, imagine you forgot what the real function looked like. How would you get the values of a, b and c, which we knew were 3, 2 and 1? Most real-world data isn't as neat as the function we plotted. We want to fit a smooth quadratic to the data, not reproduce every bit of noise. The best-fitting coefficients need not be exactly 3, 2 and 1.

Like a movie protagonist lost in the jungle, you pick up something random and start descending into madness.

## Loss functions

Well you see, we will take some arbitrary starting point, let us say 1.5 for all three parameters. Now we will compare our graph with the values of y and we soon realise that tweaking one has more effect than another. Since these are three separate values, we need to tweak all three to give us the most accurate fit. To represent how far our predictions are from the noisy observations, we use something called a loss function.

The one we use here is mean squared error (MSE). You take the difference between the actual value and what you got, square it and take the mean across all the data points. Once you add that to the widget, you can see that moving some knobs has more effect on the loss than moving others.

```python
def mse(preds, acts): return ((preds - acts)**2).mean()
```

We need a loss function because we cannot manually tweak millions of knobs. Libraries like PyTorch can calculate how the loss changes with respect to each parameter, which allows us to automate the search for a minimum.

## PyTorch

One thing that immediately bit me was the usage of PyTorch. While the first two lessons, due to mostly using fast.ai, had a somewhat hard ceiling on rabbitholing, this was the first lesson where I rabbitholed pretty hard. See, PyTorch is not something I have used as much since I mostly do not write neural nets. It has its own conventions and it also has its own ways of seeing the world.

You can rabbithole into the lower-level things like how it executes what, and also the higher-level ones such as core AI concepts, since the lib exists to make the work of people who already know them easier. Not knowing either the scientific computing part or the GPU one did make me rabbithole into some things. I do not recommend you do it too hard.

## Descent into madness

Once you have the loss function, you can calculate the gradients. Each parameter has some effect on the loss, described locally by its partial derivative. Thankfully PyTorch calculates these for you through [autograd](https://pytorch.org/tutorials/beginner/basics/autogradqs_tutorial.html). Once you have your gradients, you update the parameters in the opposite direction to their respective gradients, scaled by a small number called the learning rate.

Say you have abc as 1.5, 1.5 and 1.5 (respectively) and their respective gradients are -11.45, -2.8 and -4.9. A negative gradient here means that increasing the corresponding parameter a little would decrease the loss. A larger magnitude means a steeper slope. Jeremy uses a learning rate of 0.01 so that we do not jump too far. Too large a learning rate can cause us to overshoot the minimum, while too small a one makes things painfully slow.

You need to do this by hand a few times. This post cannot really get into the weeds of it. This loop runs five times, each time recalculating the loss and its gradients, updating the parameters and zeroing the accumulated gradients before the next iteration. `requires_grad_()` flags the parameters for gradient calculation, `backward()` fills their `.grad`, and `no_grad()` keeps the parameter update itself out of the computation graph.

```python
def quad_mse(params):
    f = mk_quad(*params)
    return mse(f(x), y)

abc = torch.tensor([1.5, 1.5, 1.5]).requires_grad_()

for _ in range(5):
    loss = quad_mse(abc)
    loss.backward()
    with torch.no_grad():
        abc -= abc.grad * 0.01
        abc.grad.zero_()
    print(quad_mse(abc).item())
```

![The initial quadratic and the quadratic after five gradient descent updates.](/images/lesson-3/gradient-descent.webp)

*Recreated from the seed in my checked-in notebook: MSE goes from 5.83 to 4.53 after five updates. The numbers depend on the noise and the starting parameters.*

## ReLUs

Now the other thing introduced here is what AI folks call ReLU (rectified linear unit). Think of computer graphics: a series of tiny straight segments with enough bends can look like a curve to us. Think of ReLUs that way. We use a simple line equation of y = mx + b to get a line and clip the negative values to zero. This is what gives us a bend. Add two rectified lines together and make an interactive diagram, voilà, you can see it go from simple lines to something with several bends.

```python
def rectified_linear(m, b, x):
    return torch.clip(m*x + b, min=0)

def double_relu(m1, b1, m2, b2, x):
    return rectified_linear(m1, b1, x) + rectified_linear(m2, b2, x)
```

![Two rectified linear functions and their sum, showing the bends.](/images/lesson-3/two-relus.webp)

*An example of two ReLUs with different slopes and intercepts.*

With weighted combinations of enough ReLUs and gradient descent to find their parameters, you get the core idea behind a neural network. Jeremy mentions how a student in his earlier course said that what fast.ai was teaching him was akin to this photo of an owl. You are told that you can draw an owl in two steps, the first being draw two circles and the second being draw the rest of the damn owl.

I really liked that part and that photo is even on [my Instagram](https://www.instagram.com/share/BAXeygdTFF).

[![My Instagram post from December 2023 showing the two-step owl illustration from the lecture.](/images/lesson-3/owl-instagram.webp)](https://www.instagram.com/share/BAXeygdTFF)

*My Instagram post from 8 December 2023: “Favorite slide ever”.*

## Matrix multiplication

Once you have more than one input (say, the pixels of an image) and a lot of these units, writing out every multiplication and addition by hand would be a pain. Matrix multiplication lets you do those weighted sums for many inputs and many neurons in one operation, after which you can apply the ReLU. This is also one of the reasons why GPUs are so useful for deep learning; they are very good at doing a lot of these multiplications and additions in parallel. Jeremy uses [this interactive matrix multiplication visualisation](https://matrixmultiplication.xyz/) to demonstrate it.

## Deep Learning for consultants

Jeremy was a consultant before becoming the powerhouse researcher and founder that he is now. Consultants use Excel a lot and the last portion of this lesson has us train a full model in Excel using the [Kaggle Titanic dataset](https://www.kaggle.com/competitions/titanic/data).

He first encodes the categorical variables (such as passenger class), normalizes age, takes the log of fare plus one and adds a column of ones for the constant term, or bias. The linear model is a weighted sum of those inputs, calculated using `SUMPRODUCT`. Then we use Solver to minimize the squared error by changing the weights. Add another set of weights, apply a ReLU to each of the two linear outputs, add them together and we have a small neural network. Jeremy then expresses the same calculation with `MMULT`.

I use Manjaro and do not have Excel. I also cannot use Excel and the sight of it makes me dread life. I had to set up [Google Sheets](https://docs.google.com/spreadsheets/d/1-Y9vYJAHiLq_ZDsd1rpJz8jLE7LYACjACyKEOsznGbk/edit) for this since using a CLI with LibreOffice seemed harder. I got a few Solver extensions which both run out in 7 days and had to effectively let the LLM do it. I simply am terrible with Excel. None of it makes sense to me but the demonstration is really helpful.

![Jeremy's Excel Solver demonstration with total loss 55.78 and its formula visible.](/images/lesson-3/excel-solver.webp)

*Jeremy's Excel demonstration in [Lesson 3, around 1:14:05](https://www.youtube.com/watch?v=hBBOjCiFcuo&t=4445s).*

One thing I was stuck on was that Jeremy was starting out with a total loss of 55.78 and I was getting something around 700. In that particular frame, the formula is `SUM(AD662:AD715)`, which only includes 54 rows, not the whole dataset. The initial weights also matter. My working sheet's Linear tab still uses that short range, so the Solver result there is not a full-dataset fit. I have linked a separate verified reference with the full 712 complete rows below.

## Second passes

Lesson 5 covers the same Titanic dataset where we drill harder and do this with Python instead of just Excel. In lesson 0 and even 1, we are told to do multiple passes. I can rabbithole harder into PyTorch and what the math behind regression and ReLU does or how autograd works under the hood but I will not do that.

I remember doing CLRS a few months ago, easily the hardest technical book I have touched. My reading group and I vowed to do it cover to cover, which is truly an insane masochistic ask. We all stopped after 6 or so chapters because we lost momentum.

You need momentum and a lot of things become clear with time. You cannot stay stuck for too long on a lesson. I am a programmer, so me rabbitholing a bit is fine but please be aware. I cannot tell where one should stop, many usually do less than more but I will have to defer Excel calisthenics to another time.

Fast.ai is different from nearly every other course because it treats that as an important thing. It is fine to give your best, have doubts and move on, just ensure that you revisit what troubles you a little each day and in time it clicks.

## NLP

And now we enter [lesson 4](https://course.fast.ai/Lessons/lesson4.html) which touches upon NLP. I remember watching this lesson 3 years ago. There was a small description of how ULMFiT and BERT differ in their pretraining, with the former predicting the next word and the latter using a Transformer with masked language modelling. I have met many people who find that explanation very useful for getting a brief intuitive sense of how language models work at a macro level.

I hope this takes less time. For now I am somewhat happy with the progress though I would prefer doing one lesson every two days.

## Recreating things cold

This is extremely important. I pattern match a lot which is a terrible thing. I did this lesson cold at least thrice just to ensure that I could explain what and why is happening. This course does not offer you money for simply doing it for the sake of it. I want to have a deeper and more rigorous go-through simply because I want to.

My first time I simply could get away with brute pattern matching and could justify not knowing what was happening but internally being sure that I would at least be able to make it cold. Nope, I actually did not even know what the model was even predicting. See, I was so lost in the syntax, I forgot that the point of the quadratic function was to show how we can infer an underlying function from noisy data. We make that data by adding some randomness to a real function with a, b and c being 3, 2 and 1. Then we take 1.5, 1.5 and 1.5 as the parameters and use gradient descent to try to recover the shape of the original function. Similarly, I kept forgetting why we were using f(x) instead of x or y even though all three are completely different values. x is the input, y is the noisy observation and f(x) in the loss function is the prediction from our current quadratic.

I rederived the full lesson from scratch a fourth time and this time I got stuck on the intricacies of when and where to use `requires_grad_`. I had been trying to pattern match my way through the proportional changes to the parameters.

In Python I was used to seeing updates like `a -= a * something`. So when I did `abc -= abc*0.1`, it gave me wildly off answers. I checked and saw that I was using 10 percent, not the 1 percent that Jeremy uses. I changed it to 0.01 and it still got worse. Instead of lowering, the loss kept climbing. I looked at the original notebook, saw a real example and then it finally clicked that the update is proportional to the gradient, not the parameter itself: `abc -= abc.grad * 0.01`. The learning rate is not a percentage of the parameter. Furthermore, I could only catch this bug because I had the video open in the background and any time I had numbers that deviated, it was me who was fucking up since the fixed seed ensures a high level of repoduceability.

I get some vague ideas of how various things can work. The best ideas need a solid layer of mechanical fluency and mastery where you do not just rely on pattern matching. This is also why I rabbithole harder than many because my natural tendency is of not exerting any effort.

Anyhow, I am fortunate to be doing this with LLMs helping me out and for the fact that this even exists. Until next time.

## Notebooks and resources

- **[My Lesson 3 quadratic notebook](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson03-nn.ipynb)** ([Open in Colab](https://colab.research.google.com/github/shekhawatxyz/fastai-2022/blob/master/experiments/lesson03-nn.ipynb))
- [Jeremy's Lesson 3 lecture and notebooks](https://course.fast.ai/Lessons/lesson3.html#resources) ([YouTube](https://www.youtube.com/watch?v=hBBOjCiFcuo))
- [Original Titanic Excel workbook](https://docs.google.com/spreadsheets/d/1-VdmYrCYt2RhZ_8aMxiELkNQ5AVBFDB3/edit) / [Kaggle Titanic dataset](https://www.kaggle.com/competitions/titanic/data)
- [My Titanic Google Sheet — work in progress](https://docs.google.com/spreadsheets/d/1-Y9vYJAHiLq_ZDsd1rpJz8jLE7LYACjACyKEOsznGbk/edit)
- [Verified Google Sheets reference — access may be restricted](https://docs.google.com/spreadsheets/d/16-i2BBQXSs5vFa8hp1-AzV1Q3JjF0LtMpluV9bn6aN4/edit)
- [Separate Titanic Python reference notebook](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson03-titanic.ipynb) and [verification notes](https://github.com/shekhawatxyz/fastai-2022/blob/master/experiments/lesson03.md)
