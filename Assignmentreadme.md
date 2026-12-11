# Chinese Character To Element
Name: Jun Hao Chin

Student Number: C24519656
Class Group: Qiu Xie, Jun Hao Chin, Ronan Canales

Video:

https://streamable.com/r4lbdc

# Description of the project
This is a  VR game where you can learn Five Elements in Chinese. Players use hand tracking to write Chinese characters with their index finger. Completed characters casts a different element, and the player uses it to solve 4 puzzle levels.
This project's main goals are to teach how to write chinese character with the right pattern and meaning.

There will be 5 different elements in the game:

1. **土 Earth** When earth is detected it raise a stone pillar to cross the cliff.

2. **水 Water** When water is detected player gets water ability to shoot at the basket above the wheel to lower drawbridge.
   
3. **木 Wood** When wood is detected it grows a tree allow player to cross the cliff.

4. **火 Fire**  When fire is detected player will have a fire ability to shoot, 

5. **金 Metal** When metal is detected a key will appear to unlock the door.

# Instructions for use
**How to run**
1. Connect VR headset to PC/Laptop
2. Run the game in Godot to VR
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
| Hands | Modified from hand tracking demo |


# References
* Godot docs: https://docs.godotengine.org/en/stable/tutorials/xr/openxr_hand_tracking.html?utm_source=
* Godot documentations: https://docs.godotengine.org/
* Godot XR Tools: https://github.com/GodotVR/godot-xr-tools

# What I am most proud of in the assignment
I am most proud of when I succressfully connected the quest 3s to godot and able to run on qeust 3s this took me a while to connect. Im also proud of how I got the teleport using hand tracking and ray cast to control to work.
And I was able to get the shooting effect to spawn on hand to work using open hand tracking.
# What I learned
I learned the most are how to connect the VR headset to Godot using plugins and making a game using OpenXR and hand tracking. Hand tracking in Godot is interesting to use. 
I learned how to track open hand movements for shooting something on hand with calculating the movement of each finger to detect if the hand is open or closed.
This project helped me gain experience in developing a VR game and understand how to create interactions using hand tracking.

Like this one here I learned how to get the position of each finger, calculate if finger is straight or bent.
<img width="812" height="533" alt="image" src="https://github.com/user-attachments/assets/7d6a2b47-ba98-422b-b168-794d6ee810ee" />

# Proposal submitted earlier can go here:
See [PROPOSAL.md](README.md)
