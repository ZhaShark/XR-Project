# Chinese Character to Element

Name: Qiu Xie

Student Number: C23414514

Class Group:Qiu Xie, Jun Hao Chin, Ronan Canales

Video:

[](https://youtu.be/7VYC34lGafk)

# Description of the project

This project combines Chinese culture with XR technology. Users can write Chinese characters in the air and transform them into the five elements: metal, wood, water, fire and earth. My part focuses on hand tracking, air drawing, character recognition and element generation.

# Instructions for use

- Open the project in Godot and run it on Meta Quest 3S.
- Pinch the right thumb and index finger to draw.
- Pinch the left thumb and index finger to recognise the character.
- Pinch the left thumb and middle finger to clear and restart.

# How it works

The system uses OpenXR to track fingertip positions and create 3D strokes. The stroke coordinates can be saved as JSON. The drawing is converted into 2D coordinates, normalised and compared with predefined character templates. When a character is recognised, a corresponding 3D element is generated with animation.

# List of classes/assets in the project

| Class/asset                    | Source                                                     |
| ------------------------------ | ---------------------------------------------------------- |
| hand_drawing.gd                | Developed for this project                                 |
| character_recognizer.gd        | Developed for this project                                 |
| element_manager.gd             | Developed for this project                                 |
| Hand tracking scene and assets | Based on [Godó Hands](https://github.com/skooter500/hands) |
| Five element models            | Created using Godot meshes                                 |
|                                | Modified from [reference]()                                |
| MyClass2.cs                    | From [reference]()                                         |

# References

* [skooter500/hands](https://github.com/skooter500/hands)
* [OpenXR hand tracking — Godot Engine (stable) documentation in English](https://docs.godotengine.org/en/stable/tutorials/xr/openxr_hand_tracking.html)
* [XRHandTracker — Godot Engine (stable) documentation in English](https://docs.godotengine.org/en/stable/classes/class_xrhandtracker.html)
* [Signal — Godot Engine (stable) documentation in English](https://docs.godotengine.org/en/stable/classes/class_signal.html)
* [Tween — Godot Engine (stable) documentation in English](https://docs.godotengine.org/en/stable/classes/class_tween.html)

# What I am most proud of in the assignment

I am most proud of creating a complete interaction where users can draw Chinese characters with their hands and see them transform into 3D elements.

# What I learned

I learned how to use Godot, OpenXR and GDScript to develop an interactive XR experience. I also improved my understanding of hand tracking, character recognition, debugging and teamwork using GitHub.

# Proposal submitted earlier can go here:

[XR-Project/README.md at main · ZhaShark/XR-Project](https://github.com/ZhaShark/XR-Project/blob/main/README.md)


