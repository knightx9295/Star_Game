************************************* INTRODUCTION *************************************

This is a simple console-based game written completely in 
Assembly laguage x8086. It primarily focuses on manual data
handling, timer ticks and keyboard interrupt inputs to make a 
sterik move across the screen. The goal is to reach the coordinate 
(0,0) marked as red and to dodge the obstacles marked
green.

*************************************** DETAILS ***************************************

Game logic inludes manual register handling as pointers
to access arrays using bp (base pointer), bx (base register),
si and di (index registers),ax (accumulator), cx(counter).
The uses stack to push and pop values to pass them as
parameters to subroutines written for each functionality
of the game. It uses interrupt 8h and 9h which are timer
and keyboard inetrrupts. Interrupt hooking is done along with
unhooking at the end to prevent the dosbox from malfunctioning
after the game ends. Timer interrupt is for movement of 
star after certain timer ticks. Keyboard interrupt is 
for the checking of last pressed key. Also console
msg printing is done through string instructions manually
and extra segment pointing to 0xb800 address.

********************************* RUNNING INSTRUCTIONS *********************************

1. Download dosbox emulator along with nasm.exe, afd.exe
and cwsdpmi.exe
2. Keep the game.asm file in the same folder as nasm, afd
and cwsdpmi are in
3. Run dosbox emulator and then mount full path
as => 
mount x [complete path to folder conataining game and above listed files]
x:
4. Compile the game.asm file by running following command:
nasm game.asm -o game.com
5. A game.com file will be created which you can simply run by 
typing:
game.com
6. To see the register values or debugging the game:
afd game.com

********************************* HELPING MATERIAL ************************************

Visit the link given below.
https://drive.google.com/drive/folders/19OKuQ2a7Gv5jlCRHAAnDmeyflhZOdK7m?usp=drive_link
Download the Assembly folder and extract it in C drive with the same name (Assembly).
Go to Dosboxportable\data\settings
Open Notepad and Click and drag dosbox.config file to notepad
Enter the following

mount x [complete path to folder conataining game and above listed files]
x:

NOTE: you have to write the above command at the end of config file
after [autoexec] as lines after this will be executed automatically
when dosbox is launched. So you dont have to manually mount everytime.