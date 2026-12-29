"""Historical perspective experiment. Requires the original scene correspondences."""
from pathlib import Path

import numpy as np
import cv2
import image_recognition_singlecam
import camera_realworldxyz

class camera_realtimeXYZ:

    #camera variables
    cam_mtx=None
    dist=None
    newcam_mtx=None
    roi=None
    rvec1=None
    tvec1=None
    R_mtx=None
    Rt=None
    P_mtx=None

    #images
    img=None


    def __init__(self):

        imgdir = str(Path("images").resolve()) + "/"
        savedir="camera_data2/"
        self.imageRec=image_recognition_singlecam.image_recognition(False,False,imgdir,imgdir,False,True,False)

        #self.imageRec=image_recognition_singlecam.image_recognition(True,False,imgdir,imgdir,True,True)

        self.cam_mtx=np.load(savedir+'cam_mtx.npy')
        self.dist=np.load(savedir+'dist.npy')
        self.newcam_mtx=np.load(savedir+'newcam_mtx.npy')
        self.roi=np.load(savedir+'roi.npy')
        self.rvec1=np.load(savedir+'rvec1.npy')
        self.tvec1=np.load(savedir+'tvec1.npy')
        self.R_mtx=np.load(savedir+'R_mtx.npy')
        self.Rt=np.load(savedir+'Rt.npy')
        self.P_mtx=np.load(savedir+'P_mtx.npy')

        s_arr=np.load(savedir+'s_arr.npy')
        self.scalingfactor=s_arr[0]
    

        self.inverse_newcam_mtx = np.linalg.inv(self.newcam_mtx)
        self.inverse_R_mtx = np.linalg.inv(self.R_mtx)
    
    def previewImage(self, text, img):
        #show full screen
        #cv2.namedWindow(text, cv2.WND_PROP_FULLSCREEN)
        #cv2.setWindowProperty(text,cv2.WND_PROP_FULLSCREEN,cv2.WINDOW_FULLSCREEN)

        cv2.imshow(text,img)
        cv2.waitKey(2000)
        cv2.destroyAllWindows()

    def undistort_image(self,image):
        image_undst = cv2.undistort(image, self.cam_mtx, self.dist, None, self.newcam_mtx)

        return image_undst

    def load_background(self,background):
        self.bg_undst=self.undistort_image(background)
        self.bg=background

    def detect_xyz(self,image,calcXYZ=True,calcarea=False):

        image_src=image.copy()
        
        #if calcXYZ==True:
        #    img= self.undistort_image(image_src)
        #    bg = self.bg_undst
        #else:
        img=image_src
        bg=self.bg
                    
        XYZ=[]
        #self.previewImage("capture image",img_undst)
        #self.previewImage("bg image",self.bg_undst)
        obj_count, detected_points, img_output=self.imageRec.run_detection(img,self.bg)

        if (obj_count>0):

            for i in range(0,obj_count):
                x=detected_points[i][0]
                y=detected_points[i][1]
                w=detected_points[i][2]
                h=detected_points[i][3]
                cx=detected_points[i][4]
                cy=detected_points[i][5]

                cv2.rectangle(img,(x,y),(x+w,y+h),(0,255,0),2)
                
                #draw center
                cv2.circle(img,(cx,cy),3,(0,255,0),2)

                
                cv2.putText(img,"cx,cy: "+str(self.truncate(cx,2))+","+str(self.truncate(cy,2)),(x,y+h+28),cv2.FONT_HERSHEY_SIMPLEX,0.5,(0,255,0),2)
                if calcXYZ==True:
                    XYZ.append(self.calculate_XYZ(cx,cy))
                    cv2.putText(img,"X,Y: "+str(self.truncate(XYZ[i][0],2))+","+str(self.truncate(XYZ[i][1],2)),(x,y+h+14),cv2.FONT_HERSHEY_SIMPLEX,0.5,(0,255,0),2)
                if calcarea==True:
                    cv2.putText(img,"area: "+str(self.truncate(w*h,2)),(x,y-12),cv2.FONT_HERSHEY_SIMPLEX,0.5,(0,255,0),2)

        return img, XYZ

    def calculate_XYZ(self,u,v):
                                      
        #Solve: From Image Pixels, find World Points

        uv_1=np.array([[u,v,1]], dtype=np.float32)
        uv_1=uv_1.T
        suv_1=self.scalingfactor*uv_1
        xyz_c=self.inverse_newcam_mtx.dot(suv_1)
        xyz_c=xyz_c-self.tvec1
        XYZ=self.inverse_R_mtx.dot(xyz_c)
        #print("Scaling factor",self.scalingfactor)

        return XYZ


    def truncate(self, n, decimals=0):
        n=float(n)
        multiplier = 10 ** decimals
        return int(n * multiplier) / multiplier
    def main():
        
        imagePoints=np.array([
                       [1502,3185],
                       [700,197],
                       [894,208],
                       [491,331],
                       [695,342],
                       [896,353],
                       [478,487],
                       [691,497],
                       [900,508]], dtype=np.float32)
        
        im = cv2.imread(str(Path("camera_data2") / "scene.jpg"))
        cameraXYZ=camera_realworldxyz.camera_realtimeXYZ()
        #M=cv2.moments(c)
        cx=cameraXYZ.newcam_mtx[0,2]
        cy=cameraXYZ.newcam_mtx[1,2]
        fx=cameraXYZ.newcam_mtx[0,0]
        cx=int(cx)
        cy=int(cy)
        print("Real center cx",cx)
        print("Real center cy",cy)
        cv2.circle(im,(cx,cy),20,(0,0,255),5)

        # smooth the image with alternative closing and opening
        # with an enlarging kernel
        im = cv2.GaussianBlur(im, (5,5), 0)
        
        morph = im.copy()


        kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2, 2))
        morph = cv2.morphologyEx(morph, cv2.MORPH_OPEN, kernel)
        morph = cv2.morphologyEx(morph, cv2.MORPH_OPEN, kernel)
        

        #kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (20, 10))

        # take morphological gradient
        gradient_image = cv2.morphologyEx(morph, cv2.MORPH_GRADIENT, kernel)

        # split the gradient image into channels
        image_channels = np.split(np.asarray(gradient_image), 3, axis=2)

        channel_height, channel_width, _ = image_channels[0].shape

        # apply Otsu threshold to each channel
        for i in range(0, 3):
            _, image_channels[i] = cv2.threshold(~image_channels[i], 0, 255, cv2.THRESH_OTSU | cv2.THRESH_BINARY)
            image_channels[i] = np.reshape(image_channels[i], newshape=(channel_height, channel_width, 1))

        # merge the channels
        image_channels = np.concatenate((image_channels[0], image_channels[1], image_channels[2]), axis=2)

        # save the denoised image
        cv2.imwrite('output.jpg', image_channels)
        image=cv2.imread("output.jpg")
        #images = [cv2.imread(file) for file in glob.glob("*.jpg")]
        #image= cv2.imread("output.jpg")
        #image = imutils.resize(image, width=227)
        #image = image_resize(image, height = 227)
        #image = cv2.resize(image, (164, 164))
        #img_gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
        # apply binary thresholding
        #ret, thresh = cv2.threshold(img_gray, 150, 255, cv2.THRESH_BINARY)
        img_gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
        #img_gray = cv2.blur(img_gray,(5,5))
        #img_gray = cv2.bilateralFilter(img_gray, 1, 175, 175)
        #edges = cv2.Canny(img_gray,100,200)


        ret, thresh = cv2.threshold(img_gray, 0, 255, cv2.THRESH_BINARY_INV | cv2.THRESH_OTSU)
        # visualize the binary image
        #se = np.ones((10,10),np.uint8)
        #thresh = cv2.morphologyEx(thresh, cv2.MORPH_OPEN, se)
        # detect the contours on the binary image using cv2.CHAIN_APPROX_NONE
        contours, hierarchy = cv2.findContours(image=thresh, mode=cv2.RETR_TREE, method=cv2.CHAIN_APPROX_NONE)

        height, width, channels = image.shape
        #print(height)
        #print(width)
       # print(channels)
        obj_count=len(contours)
        print(obj_count)
        area=0
        length=0
        image_copy = image.copy()
        cv2.drawContours(image=image_copy, contours=contours, contourIdx=-1, color=(0, 255, 0), thickness=1, lineType=cv2.LINE_AA)
        #for c in range(len(contours)):
          #  area += cv2.contourArea(contours[c])
           # length += cv2.arcLength(contours[c],True)
        #print("Area of the crack", area)
        #print("length of the crack", length)
        Parea=0
        Rarea=0

        for c in contours:
            area = cv2.contourArea(c)
            x0=0
            y0=0



 
            if area > 25.5:
                x,y,w,h = cv2.boundingRect(c)
#                 cameraXYZ=camera_realworldxyz.camera_realtimeXYZ()
                M=cv2.moments(c)
#                 cx=cameraXYZ.newcam_mtx[0,2]
#                 cy=cameraXYZ.newcam_mtx[1,2]
#                 fx=cameraXYZ.newcam_mtx[0,0]
#                 cx=int(cx)
#                 cy=int(cy)
                cx=int(M['m10']/M['m00']) 
                cy=int(M['m01']/M['m00'])
                #cv2.putText(image_copy,"x,y: "+str(cx)+","+str(cy),(x,y+h+1),cv2.FONT_HERSHEY_SIMPLEX,1,(0,0,255),1)
                #print("cx",cx)
                #print("cy",cy)
                #cv2.circle(image_copy, (200,471), 10, (0, 0, 255), -1)
                #area1= M['m00']
                #print("contour area", area1)
                #print(cx)
                #print(cy)
                #cv2.circle(im,(cx,cy),20,(0,0,255),2)
                #print("X in pixel ", x)
                #print("Y in pixel ", y)
                cv2.rectangle(image_copy,(x,y),(x+w,y+h),(0,0,255),1)

                #cv2.rectangle(image_copy,(x,y),(x+w,y+h),(255,0,0),2)
                #print("Distance in real world") 
                
                x2=x+w
                y2=y+h
#                 X,Y,Z= cameraXYZ.calculate_XYZ(32,479)
#                 print("X",X)
#                 print("Y",Y)
#                 print("Z",Z)
                X,Y,Z= cameraXYZ.calculate_XYZ(x,y)
                M,N,P= cameraXYZ.calculate_XYZ(x2,y2)
                #XYZ= cameraXYZ.calculate_XYZ(100,100)


               ############pixel distance##############################
                distx = np.sqrt((x - x2)*(x - x2))
                disty = np.sqrt((y - y2)*(y - y2))
                #print("distance X: ",distx) 
               # print("distance Y: ",disty) 

                print("Pixel area: ", float(distx*disty)) 
                ar=float(distx*disty)
                Parea+= ar
                print("Total Pixel area: ", Parea) 


                #print("pixel x:",x)
               # print("pixel y:",y)
               # print("pixl x1:",x2)
               # print("pixel y1:",y2)
                cv2.drawContours(image_copy,c,-1,(0,0,255),1)
                cv2.imwrite('result/output1.jpg', image_copy)  
               # print(area)
        # draw contours on the original image
#         print("Distance in real world") 
#         cameraXYZ=camera_realworldxyz.camera_realtimeXYZ()
#         X,Y,Z= cameraXYZ.calculate_XYZ(x,y)
#         M,N,P= cameraXYZ.calculate_XYZ(x2,y2)
#         #XYZ= cameraXYZ.calculate_XYZ(100,100)
#         x2=x+w
#         y2=y+h
        
        
#         distx = np.sqrt((x - x2)*(x - x2))
#         disty = np.sqrt((y - y2)*(y - y2))
#         print("distance X: ",distx) 
#         print("distance Y: ",disty) 
        
#         print("Pixel area: ", float(distx*disty)) 
        #print("Controur area",area)
##########################Real world distance########################################
                distanceX = np.sqrt((X - M)*(X - M))
                distanceY = np.sqrt((Y - N)*(Y - N))
                #print("distance X: ",distanceX) 
                #print("distance Y: ",distanceY) 

                print("Real world area: ", float(distanceX*distanceY)) 
                Rar=float(distanceX*distanceY)
                Rarea+=Rar
                print("Total Real world area: ", Rarea) 
                

        #print(XYZ)
        #print(MNP)

        cv2.imwrite('result/output1.jpeg', image_copy)               
        # see the results
        cv2.imshow('None approximation', image_copy)
        cv2.waitKey(10000)
        cv2.imwrite('contours_none_image1.jpg', image_copy)
        cv2.destroyAllWindows()
        



    if __name__ == '__main__':
        main()
