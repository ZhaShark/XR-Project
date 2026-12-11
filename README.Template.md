# Project Title

Name: Chinese Character to Element

Student Number: C24781459
Class Group: Qiu Xie, Jun Hao Chin, Ronan Canales

Video:

https://streamable.com/r4lbdc

# Description of the project
A VR game where you write Five Elements in Chinese. Players use hand tracking to write Chinese characters with their index finger. Completed characters casts a different element, and the player uses it to solve 4 puzzle levels.

1.**土 Earth** raise a stone pillar to cross the drop.
2. **水 Water** shoot at the basket above the wheel to lower drawbridge.
3.**木 Wood** grow a tree and teleport across its leave.
4. **(火 Fire and 金 Metal)**  shoot a fireball in the furnace, then write metal to forge a key.

# Instructions for use
**How to run**
1. Connect meta quest to PC/Laptop
2. Open 'hand-tracking' folder
3. godó_hands.tscn is the main scene

**Hand Tracking Controls**

![Controls](Controls.PNG)

1) **Write character:** pinch right thumb and index.
2) **Cast water/fire:** open left hand to shoot.
3) **Teleport:** point left index at floor and pinch thumb and middle finger to confirm.
4) Follow the signs in each level to know how to right the characters.

# How it works
- OpenXR tracking follow the fingertip, and finger path is drawn as 3D strokes.
- Strokes are compared with saved templates of the characters.
- Each character triggers its element. Water and fire spawn projectiles from the left palm.
- a ray from the pointing fingers finds a walkabkle floor and moves the player there

# List of classes/assets in the project

| Class/asset | Source |
|-----------|-----------|
| Scripts | Self written by every member |
| Godot xr tools | From openxr vendors |
| debug_draw_3d | From (https://github.com/DmitriySalnikov/godot_debug_draw_3d) |
| Audio | From www.myinstants.com |
| Hands | Modified from hand tracking demo |


# References
* Godot documentations: https://docs.godotengine.org/
* Godot XR Tools: https://github.com/GodotVR/godot-xr-tools
* Audio: myinstant.com

# What I am most proud of in the assignment
I am proud of how the levels turned out in VR. Seeing every interaction from writing the characters and its effects worked out well. Im proud of the juice I was able to add to the game such as audio and environment lighting. Each level all had their own unique audio and interaction
like the stone grinding when the pillars lift and the tree bursting out of the ground. I also gave the game a moody sky, lighting and glow which made the levels more atmospheric in the headset.

# What I learned
I learned how to build a game in VR with OpenXR and hand tracking, and how different it is to design a VR game compared to a normal game. Things like how far the player can teleport, where the UI sits and how big objects feel had to be tested in the headset.
Balancing the game was also much more difficult and different than a normal game, certain platforms had to be adjusted depending on how far the player in VR can see and reach, which isn't usually a problem in a normal game.

# Proposal submitted earlier can go here:
See [PROPOSAL.md](PROPOSAL.md)

