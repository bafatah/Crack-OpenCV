%**************************************************************************
%*****************************Total Crack Detection************************
%**************************************************************************
clc; % Clear the command window.
close all;  % Close all figures (except those of imtool.)
imtool close all; % Close all imtool figures if you have the Image Processing Toolbox.
clear;  % Erase all existing variables. Or clearvars if you want.
workspace;  % Make sure the workspace panel is showing.
format long g;
format compact;
fontSize = 14;
R_sel=input('Enter The Binarize Resolution R_sel value for Image = ');
%**************************************************************************
% *********************To Read the crack images****************************
%**************************************************************************
I = imread('crack.jpeg');
%**************************************************************************
% *********************To Show The Original Images*************************
%**************************************************************************
figure(1);
subplot(2, 2, 1); 
imshow(I); 
axis on; 
title('Original Image','FontSize', fontSize);
%**************************************************************************
% I1 = imresize(I, 0.5);
% size(I1)
% figure, imshow(I1)
% I2 = imresize(I, [100, 200]);

% ***********************To Show Gray Scale Image**************************
%**************************************************************************
Ig=I(:,:,1);
subplot(2, 2, 2); 
imshow(Ig);
axis on; 
title('Gray Scale Image','FontSize', fontSize);
%**************************************************************************
%*************************** Binarize the image ****************************
%**************************************************************************
Ib=Ig<R_sel;
Ik=Ib*255;
subplot(2, 2, 3); 
imshow(Ik);
axis on; title('thresholded image', 'FontSize', fontSize);
Iw=(1-Ib)*255;
subplot(2, 2, 4); 
imshow(Iw);
axis on; 
title('Initial Binary Image', 'FontSize', fontSize);
%**************************************************************************
%*************************** To write the image****************************
%**************************************************************************
imwrite(Iw,'out_3b.jpg');
%**************************************************************************
%*********************Pixel selection of the image*************************
%**************************************************************************
image = Iw;
image(image==0)=1;
imshow(image);
image(image>1)=0;
imshow(image);
[le,wi]=size(image);
block_size=10;
ln=fix(le/block_size);
wn=fix(wi/block_size);
lrem=rem(le,block_size);
wrem=rem(wi,block_size);
victorl=linspace(block_size,block_size,ln);
victorw=linspace(block_size,block_size,wn);
victorl=[victorl lrem];
victorw=[victorw wrem];
c=mat2cell(image,victorl,victorw);
result=zeros(length(victorl),length(victorw));
for i=1:1:length(victorl)
    for j=1:1:length(victorw)
        a=cell2mat(c(i,j));
        print(a(:))
        result(i,j)=sum(a(:));
    end
end
fid=fopen('result.txt','wt');
[m,n]=size(result);
for i=1:1:m
    for j=1:1:n
        if j==n
            fprintf(fid,'%g\n',result(i,j));
        else
            fprintf(fid,'%g\t',result(i,j));
        end
    end
end
fclose(fid);
%**************************************************************************
% *************To Draw contour of color for the gray image*****************
%**************************************************************************
figure(2);
h=imcontour(result);  
grid on
% clabel(h)
% clabel(h,'manual');
%**************************************************************************
%*****************************linear regression image**********************
%**************************************************************************
J =entropy(I);
fprintf('The Entropy of Original Image =%12.5f\n',J);
A=bwarea(result);%Area of objects in binary image
fprintf('The area of Image =%12.2f\n',A);
M= mean2(result);%The global mean of the Data
M1= mean(result);%The Local mean of the Data
fprintf('The global mean of Image =%12.2f\n',M);
S = std2(result);%The global standerd diviation of the Data
S1 = std(result);%The Local standerd diviation of the Data
fprintf('The global Standard deviation of Image =%12.2f\n',S);
xl = min(min(result)); % minimum x value for pdf and cdf plot
fprintf('The global Minimume of Image =%12.2f\n',xl);
xh = max(max(result)); % maximum x value for pdf and cdf plot
fprintf('The global Maximum of Image =%12.2f\n',xh);
n=length(result);
fprintf('The the crack element number of Image =%12.2f\n',n);
%% LinearRegression Script that demonstrates linear regression
% Fit a linear model to linear or quadratic data
%% Generate the data and perform the regression
% Input
x=linspace(xl,xh,n)';
N = length(x);
% Model a polynomial, y = ax2 + mx + b
a = 1.0; % quadratic - make nonzero for larger errors
m = 1.0; % slope
b = 1.0; % intercept
sigma = S; % standard deviation of the noise
% sigma = 1.0; % standard deviation of the noise
% y0 = a*x.^2 + m*x + b;
y0 =  m*x + b;
y = y0 + sigma*randn(N,1);
% Perform the linear regression using pinv
a =[x ones(N,1)];
c =pinv(a)*y;
yR = c(1)*x + c(2); % the fitted line
%% Generate plots
figure (3);
plot(x,y);
hold on;
plot(x,yR,'linewidth',2);
grid on
xlabel('x');
ylabel('y');
title('Linear Regression','FontSize', fontSize);
legend('Data','Fit')
%**************************************************************************
figure (4);
plot(x,yR-y0,'linewidth',2);
grid on
title('Regression Error','FontSize', fontSize);
%**************************************************************************
figure(5);
plot(result,'o')
grid on
xlabel('Column')
ylabel('Row')
%**************************************************************************
figure (6);
plot(x,y,'*'); 
hold on;
plot(x,yR,'linewidth',2);
grid on
xlabel('x');
ylabel('y');
title('Linear Regression','FontSize', fontSize);
legend('Data','Fit')
%**************************************************************************
% inv(rand(2,2))
% pinv(rand(2,3))
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%*********************The Statistical Process For Image********************
%**************************************************************************
image_1 = (1-Ib)*.5;%%%%%%%%%%%%%%%%%%
image_1(image_1==0)=1;
image_1(image_1>1)=0;
[le_1,wi_1]=size(image_1);
block_size_1=10;
ln_1=fix(le_1/block_size_1);
wn_1=fix(wi_1/block_size_1);
lrem_1=rem(le_1,block_size_1);
wrem_1=rem(wi_1,block_size_1);
victorl_1=linspace(block_size_1,block_size_1,ln_1);
victorw_1=linspace(block_size_1,block_size_1,wn_1);
victorl_1=[victorl_1 lrem_1];
victorw_1=[victorw_1 wrem_1];
c_1=mat2cell(image_1,victorl_1,victorw_1);
result_1=zeros(length(victorl_1),length(victorw_1));
for i_1=1:1:length(victorl_1)
    for j_1=1:1:length(victorw_1)
        a_1=cell2mat(c_1(i_1,j_1));
        result_1(i_1,j_1)=sum(a_1(:));
    end
end
%**************************************************************************
%*************************The Statistical Data*****************************
%**************************************************************************
M_1= mean2(result_1);
M1_1= mean(result_1);
S_1 = std2(result_1);
S1_1 = std(result_1);
n_1=length(result_1);
xl_1 = min(min(result_1)); 
xh_1= max(max(result_1)); 
%**************************************************************************
%*******************probability density function (PDF)*********************
%*******************Cumulative Density Function (CDF)**********************
%**********************Histogram of random values**************************
%**************************************************************************
x_1=linspace(xl_1,xh_1,n_1);
P=normpdf(x_1,M_1,S_1);% calculate the pdf
P1=normpdf(x_1,M1_1,S1_1);
C=normcdf(x_1,M_1,S_1);% calculate the cdf
C1=normcdf(x_1,M1_1,S1_1);
k_1 = n_1; % number of random draws for histogram
y = normrnd(M_1,S_1,k_1,1); % draw k random numbers from (Mean, standerd diviation) distribution
%**************************************************************************
figure(7);
bar(x_1,P1); 
axis on; 
title('Normal probability density function', 'FontSize', fontSize)
hold on
%**************************************************************************
plot(x_1,P,'r','linewidth',2);
grid on
xlabel('Normal Distribution')
ylabel('Probability')
%**************************************************************************
%**************************************************************************
figure(8);
plot(x_1,C1); 
axis on; 
title('Cumulative Density Function','FontSize', fontSize) 
hold on
%**************************************************************************
plot(x_1,C,'r');
grid on
xlabel('Normal Distribution')
ylabel('Cumulative Probability')
%**************************************************************************
%**************************************************************************
figure(9);
plot(y); 
axis on; 
title('Histogram of random values', 'FontSize', fontSize)  
grid on
xlabel('Normal Distribution')
ylabel('frequency')
%**************************************************************************
%**************************************************************************
%**************************************************************************
%******************To crop the imageat any area of image*******************
%**************************************************************************
%**************************************************************************
W=input('Enter The Number of Crop Image By default = ');
r=0;
while r < W
%**************************************************************************
[I_crop, rect] = imcrop(I);
%**************************************************************************
% *********************To Show The Original cropImages*********************
%**************************************************************************
figure(11);
subplot(2, 2, 1); 
imshow(I_crop); 
axis on; 
title('Original Crop Image','FontSize', fontSize);
%**************************************************************************
% ***********************To Show Gray Scale crop Image*********************
%**************************************************************************
Ig_crop=I_crop(:,:,1);
subplot(2, 2, 2); 
imshow(Ig_crop);
axis on; 
title('Gray Scale crop Image','FontSize', fontSize);
%**************************************************************************
%*************************** Binarize the image****************************
%**************************************************************************
Ib_crop=Ig_crop<R_sel;
Ik_crop=Ib_crop*255;
subplot(2, 2, 3); 
imshow(Ik_crop);
axis on; 
title('thresholded Crop image', 'FontSize', fontSize);
Iw_crop=(1-Ib_crop)*255;
subplot(2, 2, 4); 
imshow(Iw_crop);
axis on;
title('Initial Binary Crop Image', 'FontSize', fontSize);
%**************************************************************************
%*************************To write the Crop image**************************
%**************************************************************************
imwrite(Iw_crop,'out_crop_3b.jpg');
%**************************************************************************
%*******************Pixel selection of the Crop image**********************
%**************************************************************************
image_crop = Iw_crop;
image_crop(image_crop==0)=1;
image_crop(image_crop>1)=0;
[le_crop,wi_crop]=size(image_crop);
block_size=10;
ln_crop=fix(le_crop/block_size);
wn_crop=fix(wi_crop/block_size);
lrem_crop=rem(le_crop,block_size);
wrem_crop=rem(wi_crop,block_size);
victorl_crop=linspace(block_size,block_size,ln_crop);
victorw_crop=linspace(block_size,block_size,wn_crop);
victorl_crop=[victorl_crop lrem_crop];
victorw_crop=[victorw_crop wrem_crop];
c_crop=mat2cell(image_crop,victorl_crop,victorw_crop);
result_crop=zeros(length(victorl_crop),length(victorw_crop));
for i=1:1:length(victorl_crop)
    for j=1:1:length(victorw_crop)
        a_crop=cell2mat(c_crop(i,j));
        result_crop(i,j)=sum(a_crop(:));
    end
end
fid=fopen('result_crop.txt','wt');
[m_crop,n_crop]=size(result_crop);
for i=1:1:m_crop
    for j=1:1:n_crop
        if j==n_crop
            fprintf(fid,'%g\n',result_crop(i,j));
        else
            fprintf(fid,'%g\t',result_crop(i,j));
        end
    end
end
fclose(fid);
%**************************************************************************
% *********To Draw contour of color for the new crop image*****************
%**************************************************************************
figure(12);
G=imcontour(result_crop); 
grid on
clabel(G,'manual');
%**************************************************************************
%************************linear regression Crop image**********************
%**************************************************************************
J_crop =entropy(I_crop);
fprintf('The Entropy of Original Crop Image =%12.5f\n',J_crop);
A_crop=bwarea(result_crop);%Area of objects in binary crop image
fprintf('The area of Crop Image =%12.2f\n',A_crop);
M_crop= mean2(result_crop);%The global mean of the Data
M1_crop= mean(result_crop);%The Local mean of the Data
fprintf('The global mean of Crop Image =%12.2f\n',M_crop);
S_crop = std2(result_crop);%The global standerd diviation of the Data
S1_crop = std(result_crop);%The Local standerd diviation of the Data
fprintf('The global Standard deviation of Crop Image =%12.2f\n',S_crop);
xl_crop = min(min(result_crop)); % minimum x value for pdf and cdf plot
fprintf('The global Minimume of Crop Image =%12.2f\n',xl_crop);
xh_crop = max(max(result_crop)); % maximum x value for pdf and cdf plot
fprintf('The global Maximum of Crop Image =%12.2f\n',xh_crop);
n_crop=length(result_crop);
fprintf('The the crack element number of Crop Image =%12.2f\n',n_crop);
%% LinearRegression Script that demonstrates linear regression
% Fit a linear model to linear or quadratic data
%% Generate the data and perform the regression
% Input
x_crop=linspace(xl_crop,xh_crop,n_crop)';
N_crop = length(x_crop);
% Model a polynomial, y = ax2 + mx + b
a_crop = 1.0; % quadratic - make nonzero for larger errors
m_crop = 1.0; % slope
b_crop = 1.0; % intercept
sigma_crop = S_crop; % standard deviation of the noise
% sigma_crop = 1.0; % standard deviation of the noise
% y0_crop = a_crop*x_crop.^2 + m_crop*x_crop + b_crop;
y0_crop =  m_crop*x_crop + b_crop;
y_crop = y0_crop + sigma_crop*randn(N_crop,1);
% Perform the linear regression using pinv
a_crop =[x_crop ones(N_crop,1)];
c_crop =pinv(a_crop)*y_crop;
yR_crop = c_crop(1)*x_crop + c_crop(2); % the fitted line
%% Generate plots
figure (13);
plot(x_crop,y_crop); 
hold on;
plot(x_crop,yR_crop,'linewidth',2);
grid on
xlabel('x_c_r_o_p');
ylabel('y_c_r_o_p');
title('Linear Regression of Crop Image','FontSize', fontSize);
legend('Data','Fit')
%**************************************************************************
figure (14);
plot(x_crop,yR_crop-y0_crop,'linewidth',2);
grid on
title('Regression Error of Crop Image','FontSize', fontSize);
%**************************************************************************
figure(15);
plot(result_crop,'x')
grid on
xlabel('Column')
ylabel('Row')
%**************************************************************************
figure (16);
plot(x_crop,y_crop,'+'); 
hold on;
plot(x_crop,yR_crop,'linewidth',2);
grid on
xlabel('x_c_r_o_p');
ylabel('y_c_r_o_p');
title('Linear Regression of Crop Image','FontSize', fontSize);
legend('Data','Fit')
%**************************************************************************
%**************************************************************************
% inv(rand(2,2))
% pinv(rand(2,3))
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
%*****************The Statistical Process For Crop Image*******************
%**************************************************************************
image_crop_1 = (1-Ib_crop)*.5;%%%%%%%%%%%%%%%%%%%%
image_crop_1(image_crop_1==0)=1;
image_crop_1(image_crop_1>1)=0;
[le_crop_1,wi_crop_1]=size(image_crop_1);
block_size_crop_1=10;
ln_crop_1=fix(le_crop_1/block_size_crop_1);
wn_crop_1=fix(wi_crop_1/block_size_crop_1);
lrem_crop_1=rem(le_crop_1,block_size_crop_1);
wrem_crop_1=rem(wi_crop_1,block_size_crop_1);
victorl_crop_1=linspace(block_size_crop_1,block_size_crop_1,ln_crop_1);
victorw_crop_1=linspace(block_size_crop_1,block_size_crop_1,wn_crop_1);
victorl_crop_1=[victorl_crop_1 lrem_crop_1];
victorw_crop_1=[victorw_crop_1 wrem_crop_1];
c_crop_1=mat2cell(image_crop_1,victorl_crop_1,victorw_crop_1);
result_crop_1=zeros(length(victorl_crop_1),length(victorw_crop_1));
for i_crop_1=1:1:length(victorl_crop_1)
    for j_crop_1=1:1:length(victorw_crop_1)
        a_crop_1=cell2mat(c_crop_1(i_crop_1,j_crop_1));
        result_crop_1(i_crop_1,j_crop_1)=sum(a_crop_1(:));
    end
end
%**************************************************************************
%*************************The Statistical Data*****************************
%**************************************************************************
M_crop_1= mean2(result_crop_1);
M1_crop_1= mean(result_crop_1);
S_crop_1 = std2(result_crop_1);
S1_crop_1 = std(result_crop_1);
n_crop_1=length(result_crop_1);
xl_crop_1 = min(min(result_crop_1)); 
xh_crop_1 = max(max(result_crop_1)); 
%**************************************************************************
%*******************probability density function (PDF)*********************
%*******************Cumulative Density Function (CDF)**********************
%**********************Histogram of random values**************************
%**************************************************************************
x_crop_1=linspace(xl_crop_1,xh_crop_1,n_crop_1);
P_crop=normpdf(x_crop_1,M_crop_1,S_crop_1);% calculate the pdf
C_crop=normcdf(x_crop_1,M_crop_1,S_crop_1);% calculate the cdf
k_crop_1 = n_crop_1; % number of random draws for histogram
y_crop = normrnd(M_crop_1,S_crop_1,k_crop_1,1); % draw k random numbers from (Mean, standerd diviation) distribution
%**************************************************************************
%**************************************************************************
figure(17);
bar(x_crop_1,P_crop); 
axis on; 
title('Normal probability density function for Crop Image','FontSize', fontSize)
hold on
%**************************************************************************
plot(x_crop_1,P_crop,'r','linewidth',2);
grid on
xlabel('Normal Distribution')
ylabel('Probability')
%**************************************************************************
%**************************************************************************
figure(18);
plot(x_crop_1,C_crop,'r','linewidth',2);
axis on; 
title('Cumulative Density Function for Crop Image','FontSize',fontSize) 
grid on
xlabel('Normal Distribution')
ylabel('Cumulative Probability')
%**************************************************************************
%**************************************************************************
figure(19);
plot(y_crop); 
axis on; 
title('Histogram of random values for Crop Image', 'FontSize', fontSize)  
grid on
xlabel('Normal Distribution')
ylabel('frequency')
%**************************************************************************
%**************************************************************************
%******************************Training RBNN*******************************
%**************************************************************************
%**************************************************************************
%% RBNN
P=result_crop;
T=result_crop;
spread=100;
goal=0.1;
MN=n;
DF=1;
net=newrb(P,T,goal,spread,MN,DF)
Y=sim(net,P);
figure(20)
plot(P,'o')
hold on
plot(Y,'+')
xlabel('Row')
ylabel('Column')
figure(21)
h=imcontour(Y,100);  
clabel(h,'manual');
N_nn=Y;
N=T;
MSE=((sum(sum((N_nn-N).^2)))./n)
N_z=sum(sum(((abs(abs(N_nn-N))))./(n)))
Train_crop=Y;
fid=fopen('Train_crop.txt','wt');
[m,n]=size(Train_crop);
for i=1:1:m
    for j=1:1:n
        if j==n
            fprintf(fid,'%g\n',Train_crop(i,j));
        else
            fprintf(fid,'%g\t',Train_crop(i,j));
        end
    end
end
fclose(fid);
%**************************************************************************
imwrite(Train_crop,'Train_crop.jpg');
Train_crop_w=(1-Train_crop)*255;
imwrite(Train_crop_w,'Train_crop_w.jpg');
figure(22)
imshow(Train_crop_w);
axis on; 
title('Initial Binary crop Traind Image', 'FontSize', fontSize);
%**************************************************************************
%**************************************************************************
%*****************************linear regression image**********************
%**************************************************************************
M_Train_crop= mean2(Train_crop_w);%The global mean of the Data
M1_Train_crop= mean(Train_crop_w);%The Local mean of the Data
S_Train_crop = std2(Train_crop_w);%The global standerd diviation of the Data
S1_Train_crop = std(Train_crop_w);%The Local standerd diviation of the Data
xl_Train_crop = min(min(Train_crop_w)); % minimum x value for pdf and cdf plot
xh_Train_crop = max(max(Train_crop_w)); % maximum x value for pdf and cdf plot
n_Train_crop=length(Train_crop_w);
%% LinearRegression Script that demonstrates linear regression
% Fit a linear model to linear or quadratic data
%% Generate the data and perform the regression
% Input
x_Train_crop=linspace(xl_Train_crop,xh_Train_crop,n_Train_crop)';
N_Train_crop = length(x_Train_crop);
% Model a polynomial, y = ax2 + mx + b
a_Train_crop = 1.0; % quadratic - make nonzero for larger errors
m_Train_crop = 1.0; % slope
b_Train_crop = 1.0; % intercept
sigma_Train_crop = S_Train_crop; % standard deviation of the noise
% sigma = 1.0; % standard deviation of the noise
% y0 = a*x.^2 + m*x + b;
y0_Train_crop =  m_Train_crop*x_Train_crop + b_Train_crop;
y_Train_crop = y0_Train_crop + sigma_Train_crop*randn(N_Train_crop,1);
% Perform the linear regression using pinv
a_Train_crop =[x_Train_crop ones(N_Train_crop,1)];
c_Train_crop =pinv(a_Train_crop)*y_Train_crop;
yR_Train_crop = c_Train_crop(1)*x_Train_crop + c_Train_crop(2); % the fitted line
%% Generate plots
figure (23);
plot(x_Train_crop,y_Train_crop);
hold on;
plot(x_Train_crop,yR_Train_crop,'linewidth',2);
grid on
xlabel('x_T_r_a_i_n');
ylabel('y_T_r_a_i_n');
title('Linear Regression of Treaning Crop Image','FontSize', fontSize);
legend('Data','Fit')
%**************************************************************************
figure (24);
plot(x_Train_crop,yR_Train_crop-y0_Train_crop,'linewidth',2);
grid on
title('Regression Error of Treaning Crop Image','FontSize', fontSize);
%**************************************************************************
figure (25);
plot(x_Train_crop,y_Train_crop,'*'); 
hold on;
plot(x_Train_crop,yR_Train_crop,'linewidth',2);
grid on
xlabel('x_T_r_a_i_n');
ylabel('y_T_r_a_i_n');
title('Linear Regression of Treaning Crop Image','FontSize', fontSize);
legend('Data','Fit')
%******************************Crope crack Area Calculation****************
Size= size(result_crop); 
count_rows=size(result_crop,1);
count_columns=size(result_crop,2);
Element_Nu = numel(result_crop); 
Zero_Nu=sum(~result_crop(:));
Crack_Pix_Nu=Element_Nu-Zero_Nu
Crack_percentages=(Crack_Pix_Nu/Element_Nu)*100
%**************************************************************************
[C, h] = imcontour(result_crop,1);
n = 0;
i = 1;
sz = size(h.ContourMatrix,2);
nn(1) = h.ContourMatrix(2,1);
xx = h.ContourMatrix(1,2:nn(1)+1);
yy = h.ContourMatrix(2,2:nn(1)+1);
area(1) = polyarea(xx,yy);
while n+nn(i)+i < sz
    n = n + nn(i);
    i = i + 1;
    nn(i)=h.ContourMatrix(2,n+i);
    xx = h.ContourMatrix(1,n+i+1:n+nn(i)+i);
    yy = h.ContourMatrix(2,n+i+1:n+nn(i)+i);
    area(i) = polyarea(xx,yy);
end
%**************************************************************************
Total_Crack_Area = sum(area)
%**************************************************************************
%**************************************************************************
%**************************************************************************
%**************************************************************************
Q_1=input('You Prefere another Crop Image [Yes=Y], [No=N]  ','s');
if Q_1=='Y'
    r = r + 1 ;
else if Q_1=='N';
        break
    end
end
end
[rows, columns, numberOfColorChannels] = size(originalImage)