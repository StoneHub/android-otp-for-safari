# Why I built Android OTP for Safari (historical draft)

*Historical draft from October 2026. This prototype has since been deprecated in favor of [TailOps](https://github.com/StoneHub/tailops-monitor) and its Android companion work.*

I use an Android phone with a Mac. I can already read my texts in Google Messages for Web, but I miss the convenience of a verification code showing up where I need it. Opening a message, finding the code, copying it, and switching back interrupts whatever I was doing.

That made me curious about Apple's on-device Foundation Models. Could a small extension notice a new message, ask the local model for its verification code, and have it ready to paste?

## Installation shaped the product

My first thought was a Chrome or Edge extension. I already knew the convenience of installing, updating, and uninstalling something through an extension store. Requiring people to configure a separate Mac helper would undo that simplicity.

Safari gave the experiment another route: a web extension packaged with its own native extension, inside one Mac app. The app handles setup; Safari owns the extension lifecycle. Could that lifecycle wake Apple's model and copy the result while the setup app was closed?

## The first useful result

A synthetic message in a background test tab reached the real Apple Foundation Model and the clipboard in 819 milliseconds, with the setup app closed. An independent clipboard comparison confirmed the fictional code. That established one narrow part of the idea; it did not prove a real text would be caught.

There was also a useful failure. An elaborate extraction prompt triggered a model guardrail error. A shorter, literal extraction request worked, with the standard guardrails unchanged. Keeping the task small helped more than adding instructions.

## What I want it to feel like

Give it permission for Google Messages, leave that tab open, and paste when a new code arrives. The local model does a specific job instead of becoming a chat interface. Existing messages should stay quiet. Status should explain whether the listener and model are ready without turning messages into a log.

The next work is practical: real incoming texts, long-idle tabs, sleep, misleading numbers, clipboard behavior, and clear controls. I want to learn whether that quiet workflow is dependable before calling it a product people should rely on.
