+++
date = '2026-12-15T17:16:25+05:30'
draft = true
title = 'Lesson 3 Neurotypical Gradient Descent'
series = "AI Journey"
+++

Lesson 3 was substantially meatier than lesson 1 and 2 combined. 1 and 2 were mostly about using very high level APIs to get a quick image classifier trained and deployed. Lesson 3 is where you start diving deeper into how a neural network works.

We have a basic equation, let us say, 3x^2 + 2x + 1. Now we plot this in an interval. After that is done, we add some random noise here, we use seed so that the experiments are not totally random and reproducible. During this lesson, settingt the seed is what helped me catch a bunch of the silly errors I committed.

Now once you have a jagged, rougher equation, image you forgot what the real one looked like. How would you get the values of a,b,c and which you knew were 3,2,1. Now most data is not a smooth function like the one plotted here, so the edges is what makes it more like the real world. We want to use basic techniques here to get as close to these values. 

Like a movie protagonist lost in the jungle, you pick up something random and start descending into madness.

# Loss functions

Well you see, we will take some random starting point, let us say 1.5 for all three. Now we will compare our graph with the values of y and we soon realise that tweaking one has more effect than other. Since these are three separate values, we need to do so where all three give us the most accurate graph, you cannot just randomly tweak them. To represent how far we are from the original, we use something called a loss function.

The one we use here is mean squared error. You take the actual, subtract with what you got, square and take the mean. Once you add that to the widget, you can see that some knobs have higher returns while some do not.

We need a loss function because we cannot manually tweak millions of knobs. Under the hood, libraries like Pytorch can take care of this and help us with our search for correct parameters. So it can help you find the local minimum where all the values are tweaked to give you the lowest possible error.

# Pytorch

One thing that immediately bit me was the usage of Pytorch. While the first two due to mostly using Fast.ai had a somewhat hard ceiling of rabbitholing, this was the first lesson where I rabbitholed pretty hard. See, Pytorch is not something I have used as much since I mostly do not write neural nets. It has it's own conventions and it also has it's own ways of seeing the world.

You can rabbithole into the lower level things like how it executes what and also the higher level ones such as core ai concepts since the lib exists to make the work of people easier who already know them. Not knowing either the scientific computing part or the gpu one did make me rabbithole into somethings. I do not recommend you do it really hard.

# Descent into madness

Once you get the loss function, you get gradients, each parameter as it stands has some relation with the loss function which is described by it's gradient, thankfully Pytorch calculates it for you. Once you have your gradients, you update the parameters that they came from in propoertion to the amount the parameters effect the loss function. So when you have abc as 1.5,1.5 and 1.5 and the gradients are -11.45, -2.8 and -4.9, then the updates to each of the three parameters is governed by the their respective gradients, lower gradient means that increasing that paramtere would improve the loss significantly.

You need to do this by hand a few times. This post cannot really get into the weeds of it. This loop below runs 5 times, each time we link the loss function, recalculate the loss and then update the parameters and then the gradients are tracked again.

# Relus

Now the other thing itroduced here is what AI folks call relu. Rectified linear units. Think of computer graphics, you have pixels, so to draw a line you can assume it to be pixels where they make tiny tiny lines with a lot of bends whihc look like circles or curves to us. Think of relu that way. We use a simple line equation of y = mx +b to get a line, we add two of these together and make an interative diagram, voila, you can see it go from a simple straight line to now having bends.

We also clip the negative here apparently because that is how you get the bend. I am on my third lesson so please do not quote me on this.

With enough relus and enough descent, you get the core of modern deep learning. Jeremy mentions how a student in his earlier course mentioned how what fast.ai was teaching him was akin to this phot of an owl. Where you are told that you can draw an owl in two steps, the first being draw two circles and the second being draw the rest of the damn owl.

I really liked that part and that photo is even on my instagram.

# Deep Learning for consultants

Jeremy was a consultant before becoming the powerhouse researcher and founder that he is now. Consultants use excel a lot and the last portion of this chapter takes us makes us train a full model in excel.

I use manjaro and do not have excel. I also cannot use excel and the sight of it makes me dread life. I had to setup google sheets for this since using a cli with libreoffice seemed harder. I got a few solver extensions which both run out in 7 days and had to effectiely let the llm do it. I simply am terrible with excel. None of it makes sense to me but the demonstration is really helpful.

# Second passes

Lesson 5 covers the same titanica dataset where we drill harder and do this with Python instead of just excel. In lesson 0 and even 1, we are told to do multiple passes. I can rabbithole harder into pytorch and what the math behind regression and relu does or how autograd works under the hood but I will not do that.

I remember doing CLRS a few months ago, easily the hardest technical book I have touched, my reading group and I vowed to do it cover to cover, which is truly an insane masochistic ask. We all stopped after 6 or so chapters because we lost momentum.

You need momentum and a lot of things become clear with time. You cannot stay stuck for too long on a lesson. I am a programmer, so me rabbitholing a bit is fine but pleae be aware. I cannot tell where one should stop, many usually do less than more but I will have to defer excel calisthenics to another time.

Fast.ai is different from nearly every other course because it treats that as an important thing. It is fine to give your best, have doubts and move on, just ensure that you revisit what troubles you daily a little and in time it clicks.

# NLP

And now we enter lesson 4 which touches upon NLP. I remember watching this lesson 3 years ago. There was a small description of how BERT and Transformers differ in their training, I have met many people who find that explanation very useful for getting a brief intuitive sense of how LLMs work at a macro level.

I hope this takes less time. For now I am somewhat happy with the progress though I would prefer doing one lesson every two days.

# Recreating things cold

This is extremely important. I pattern match a lot which is a terrible thing. I did this lesson cold at least thrice just to ensure that I could explain what and why is happening. This course does not offer you money for simply doing it for the sake of it. I want to have a deeper and more rigorous go through simply because I want to.
