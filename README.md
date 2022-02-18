# Crack-detection-OpenCV
Road crack detection and measurement is one of the most important challenges for driving safety. Although the problem has been studied for a long time, few researchers have been investigating the crack real-world measurements. Here, we develop a deep learning method that detects the road crack then applies image processing techniques for the segmentation and real-world measurements. Our method demonstrates to be able to detect and measure the real-world area of the crack.

Method:
We collected our images from the crack detection challenge and train a model using CNN (Yolov5) to locate the crack position and crop the image. Subsequently, an image processing method was used to segment the crack. Finally, camera calibration was carried out to get the intrinsic and extrinsic 

![](https://github.com/bafatah/Crack-detection-OpenCV/blob/main/example/Picture1.png)

*Overview of our method*

Crack Area Location Method 


For detecting the location of crack yolov5 is used. Yolv5 is derived from YOLO algorithm



![](https://github.com/bafatah/Crack-detection-OpenCV/blob/main/example/Picture0.png)


*Crack detection*

Crack Segmentation:

In this study, we used a threshold segmentation method to separate the crack and background to. During the process of crack propagation, the brightness in the location of the crack was darker than the background. Therefore, we set a grayscale value T to separate the crack and the background. Later we applied a cunny edge detection to efficiently contours the crack area. We remove the noise by ignoring the smaller contours. Finally, we applied a morphological gradient. 


![](https://github.com/bafatah/Crack-detection-OpenCV/blob/main/example/Picture3.png)


*Segmentation method*

Crack measurement:

In order to calibrate our camera, we use a checkboard pattern. The first step is to capture multiple images at different orientation. In our case, we take 20 pictures by keeping fix on a table.We collect 9 point and pixel central point and find their real real-world correspondence.Once we provide a couple of world points and their pixel correspondence, we can then find the mapping of our camera image plane to the world image plane, which enables us to calculate the size of the image in cm.


![](https://github.com/bafatah/Crack-detection-OpenCV/blob/main/example/Picture7.png)


*Crack measurement*


NB: You should use your own folder named result where the detected images will be saved.
