function main()
    clc; clear; close all;

    % ================= 创建 UI 界面框架 =================
    hFig = figure('Name', '车牌识别系统 —— 成都理工大学 ', ...
                  'NumberTitle', 'off', ...
                  'MenuBar', 'none', ...
                  'ToolBar', 'none', ...
                  'Position', [200, 50, 1000, 700], ... % 窗口变大一点
                  'Color', [0.94, 0.94, 0.94]);

    % 1. 顶部按钮
    uicontrol('Parent', hFig, ...
              'Style', 'pushbutton', ...
              'String', '选择图片并识别', ...
              'FontSize', 12, ...
              'FontWeight', 'bold', ...
              'Units', 'normalized', ...
              'Position', [0.02, 0.93, 0.15, 0.05], ...
              'Callback', @btnCallback);

    % 2. 结果显示文本框
    hTextResult = uicontrol('Parent', hFig, ...
                            'Style', 'text', ...
                            'String', '等待选择图片...', ...
                            'FontSize', 18, ...
                            'ForegroundColor', 'blue', ...
                            'FontWeight', 'bold', ...
                            'BackgroundColor', [0.94, 0.94, 0.94], ...
                            'Units', 'normalized', ...
                            'Position', [0.2, 0.92, 0.7, 0.06], ...
                            'HorizontalAlignment', 'left');

    % ================= 3. 创建显示图像的坐标轴 =================
    
    % --- 第一行：预处理全貌 ---
    % 1.1 原始图像
    ax_orig = axes('Parent', hFig, 'Position', [0.02, 0.60, 0.30, 0.28]);
    title(ax_orig, '1. 原始图像'); set(ax_orig, 'XTick', [], 'YTick', []); box on;

    % 1.2 边缘检测 (新增)
    ax_edge = axes('Parent', hFig, 'Position', [0.35, 0.60, 0.30, 0.28]);
    title(ax_edge, '2. 边缘检测(Sobel)'); set(ax_edge, 'XTick', [], 'YTick', []); box on;

    % 1.3 形态学滤波结果
    ax_morph = axes('Parent', hFig, 'Position', [0.68, 0.60, 0.30, 0.28]);
    title(ax_morph, '3. 形态学滤波(定位区域)'); set(ax_morph, 'XTick', [], 'YTick', []); box on;

    % --- 第二行：车牌提取详情 ---
    % 2.1 切割出的灰度车牌 (新增)
    ax_plate_gray = axes('Parent', hFig, 'Position', [0.15, 0.30, 0.30, 0.20]);
    title(ax_plate_gray, '4. 车牌截取(灰度)'); set(ax_plate_gray, 'XTick', [], 'YTick', []); box on;

    % 2.2 二值化后的车牌
    ax_plate_bw = axes('Parent', hFig, 'Position', [0.55, 0.30, 0.30, 0.20]);
    title(ax_plate_bw, '5. 车牌二值化与去边框'); set(ax_plate_bw, 'XTick', [], 'YTick', []); box on;

    % --- 第三行：字符分割 ---
    ax_chars = gobjects(1, 7);
    char_width = 0.08;
    start_x = 0.22;
    for i = 1:7
        ax_chars(i) = axes('Parent', hFig, ...
                           'Position', [start_x + (i-1)*char_width, 0.05, 0.07, 0.15]);
        set(ax_chars(i), 'XTick', [], 'YTick', []);
        title(ax_chars(i), ['字符', num2str(i)]);
    end

    % ================= 按钮回调函数 =================
    function btnCallback(~, ~)
        [filename, pathname] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp', '图像文件'; '*.*', '所有文件'}, '选择车牌图像');
        if isequal(filename, 0), return; end
        
        try
            set(hTextResult, 'String', '正在处理...', 'ForegroundColor', 'black'); drawnow;
            
            % 读取
            image_path = fullfile(pathname, filename);
            I = imread(image_path);
            imshow(I, 'Parent', ax_orig); title(ax_orig, '1. 原始图像');

            % 1. 预处理 (获取 I_final 和 I_edge)
            [I_final, I_edge] = preprocess_plate(I);
            
            imshow(I_edge, 'Parent', ax_edge); 
            title(ax_edge, '2. 边缘检测(Sobel)');
            
            imshow(I_final, 'Parent', ax_morph); 
            title(ax_morph, '3. 形态学滤波(定位区域)');
            
            % 2. 车牌定位 (获取 二值化车牌 和 灰度车牌)
            [I_plate_bw, I_plate_gray] = detect_plate_region(I, I_final);
            
            if isempty(I_plate_bw)
                set(hTextResult, 'String', '错误：未能检测到车牌区域', 'ForegroundColor', 'red');
                return;
            end
            
            imshow(I_plate_gray, 'Parent', ax_plate_gray);
            title(ax_plate_gray, '4. 车牌截取(灰度)');
            
            imshow(I_plate_bw, 'Parent', ax_plate_bw);
            title(ax_plate_bw, '5. 车牌二值化与去边框');
            
            % 3. 字符分割
            char_imgs = segment_chars(I_plate_bw);
            for k = 1:7
                if k <= length(char_imgs)
                    imshow(char_imgs{k}, 'Parent', ax_chars(k));
                    title(ax_chars(k), ['字符', num2str(k)]);
                else
                    cla(ax_chars(k));
                end
            end
            
            % 4. 识别
            char_result = recognize_chars(char_imgs);
            set(hTextResult, 'String', ['识别结果: ', char_result], 'ForegroundColor', 'red');
            fprintf('识别结果: %s\n', char_result);
            
        catch ME
            errordlg(ME.message, '错误');
        end
    end
end