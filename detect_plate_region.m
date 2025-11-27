function [I_plate, I_plate_gray_out] = detect_plate_region(I, I_final)
    I_plate = []; 
    I_plate_gray_out = []; % 初始化输出
    
    % 寻找二值图像中白的点的位置
    [rows, cols] = find(I_final == 1);
    location_of_1 = [rows, cols];

    if ~isempty(location_of_1)
        % 找到车牌区域的最小外接矩形
        min_row = min(location_of_1(:,1));
        max_row = max(location_of_1(:,1));
        min_col = min(location_of_1(:,2));
        max_col = max(location_of_1(:,2));
        
        % 给边界留一些余量
        margin = 5;
        x1 = max(1, min_row - margin);
        x2 = min(size(I,1), max_row + margin);
        y1 = max(1, min_col - margin);
        y2 = min(size(I,2), max_col + margin);
        
        I_plate_color = I(x1:x2, y1:y2, :);
        
        % 转换为灰度图
        if size(I_plate_color, 3) == 3
            I_plate_gray = rgb2gray(I_plate_color);
        else
            I_plate_gray = I_plate_color;
        end
        
        % 保存灰度图用于输出显示
        I_plate_gray_out = I_plate_gray;

        % 二值化 (OTSU)
        level = graythresh(I_plate_gray);
        I_plate_bw = imbinarize(I_plate_gray, level);
        I_plate_bw = bwareaopen(I_plate_bw, 50);
        
        % 去除最大连通域（车牌外框）
        CC = bwconncomp(I_plate_bw);
        if CC.NumObjects > 0
            stats = regionprops(CC, 'Area');
            areas = [stats.Area];
            [~, idx] = max(areas);
            
            % 创建只包含最大连通域的掩码
            I_border = false(size(I_plate_bw));
            I_border(CC.PixelIdxList{idx}) = true;
            
            % 从原图中减去边框
            I_plate_no_border = I_plate_bw & ~I_border;
            I_plate = I_plate_no_border;
        else
            I_plate = I_plate_bw;
        end
    end
end