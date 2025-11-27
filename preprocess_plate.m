%%====================预处理======================

function [I_final, I_gray] = preprocess_plate(I)
    % 显示原始图像
    %subplot(3,2,1); imshow(I), title('原始图像');
    
    % 灰度化
    if size(I, 3) == 3
        I_gray = rgb2gray(I);
    else
        I_gray = I;
    end
    %subplot(3,2,2), imshow(I_gray), title('灰度图像');

    % 边缘检测
    I_edge = edge(I_gray, 'sobel');
    %subplot(3,2,3), imshow(I_edge), title('边缘检测后图像');

    % 腐蚀
    se = [1;1;1]; 
    I_erode = imerode(I_edge, se);   
    %subplot(3,2,4), imshow(I_erode), title('腐蚀后边缘图像');

    % 闭运算（填充）
    se = strel('rectangle', [25,25]);  
    I_close = imclose(I_erode, se);            
    %ubplot(3,2,5), imshow(I_close), title('填充后图像');

    % 开运算（去除噪点）
    I_final = bwareaopen(I_close, 2000);       
    %subplot(3,2,6), imshow(I_final), title('形态滤波后图像');
end