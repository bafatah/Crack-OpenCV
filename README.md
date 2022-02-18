# Crack-detection-OpenCV
Road crack detection and measurement is one of the most important challenges for driving safety. Although the problem has been studied for a long time, few researchers have been investigating the crack real-world measurements. Here, we develop a deep learning method that detects the road crack then applies image processing techniques for the segmentation and real-world measurements. Our method demonstrates to be able to detect and measure the real-world area of the crack.

Method:
We collected our images from the crack detection challenge and train a model using CNN (Yolov5) to locate the crack position and crop the image. Subsequently, an image processing method was used to segment the crack. Finally, camera calibration was carried out to get the intrinsic and extrinsic 

![](https://github.com/bafatah/Crack-detection-OpenCV/blob/main/example/picture1.png)

*Overview of our method*



![](https://github.com/bafatah/Crack-detection-OpenCV/blob/main/result/00001_c.jpg)


*detected image*



NB: You should your own folder named result where the detected images will be saved.
