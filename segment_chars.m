%%==================字符分割=====================

function char_imgs = segment_chars(I_plate)
    % 初始化输出 Cell 数组，预存7个空位置
    char_imgs = cell(1, 7);
    
    % 使用垂直投影法
    vertical_proj = sum(I_plate, 1);

    % 平滑投影曲线
    window_size = 3;
    kernel = ones(1, window_size) / window_size;
    vertical_proj_smooth = conv(vertical_proj, kernel, 'same');

    % 动态阈值
    threshold = max(vertical_proj_smooth) * 0.1;

    % 查找字符边界
    in_char = false;
    char_start = [];
    char_end = [];

    for j = 1:length(vertical_proj_smooth)
        if vertical_proj_smooth(j) > threshold && ~in_char
            char_start = [char_start, j];
            in_char = true;
        elseif vertical_proj_smooth(j) <= threshold && in_char
            char_end = [char_end, j];
            in_char = false;
        end
    end

    if in_char
        char_end = [char_end, length(vertical_proj_smooth)];
    end

    % 过滤有效字符区域
    min_char_width = 5;
    valid_chars = [];

    for i = 1:min(length(char_start), length(char_end))
        width = char_end(i) - char_start(i);
        if width >= min_char_width
            valid_chars = [valid_chars, i];
        end
    end

    num_chars = min(7, length(valid_chars));

    %figure; % 新窗口显示字符分割
    
    if num_chars > 0
        for n = 1:num_chars
            idx = valid_chars(n);
            
            % 提取字符
            left_bound = max(1, char_start(idx) - 1);
            right_bound = min(size(I_plate, 2), char_end(idx) + 1);
            
            char_img = I_plate(:, left_bound:right_bound);
            
            % 去除字符上下空白
            row_sum = sum(char_img, 2);
            non_zero_rows = find(row_sum > 0);
            
            if ~isempty(non_zero_rows)
                top = max(1, non_zero_rows(1) - 1);
                bottom = min(size(char_img, 1), non_zero_rows(end) + 1);
                char_img = char_img(top:bottom, :);
            end
            
            %subplot(2, 4, n);
            %imshow(char_img);
            %title(['字符 ', num2str(n)]);
            
            % 统一调整到标准尺寸
            char_resized = imresize(char_img, [32, 16], 'nearest');
            char_imgs{n} = char_resized;
        end
        
        % 如果不足7个，填充空白
        for n = (num_chars+1):7
            char_imgs{n} = false(32, 16);
        end
    else
        % 备用分割方法 (保留原代码逻辑)
        X = [];
        flag = 0;
        for j = 1:size(I_plate,2)    
            sum_y = sum(I_plate(:,j));
            if (sum_y > 0) ~= flag
                X = [X j];
                flag = (sum_y > 0);
            end
        end
        
        num_segments = min(7, floor(length(X)/2));
        for n = 1:num_segments
            char_img = I_plate(:, X(2*n-1):X(2*n)-1);
            
            % 去除上下空白
            row_sum = sum(char_img, 2);
            non_zero_rows = find(row_sum > 0);
            if ~isempty(non_zero_rows)
                top = non_zero_rows(1);
                bottom = non_zero_rows(end);
                char_img = char_img(top:bottom, :);
            end
            
            %subplot(2, 4, n);
            %imshow(char_img);
            char_resized = imresize(char_img, [32, 16], 'nearest');
            char_imgs{n} = char_resized;
        end
        
        % 填充剩余空位
        for n = (num_segments+1):7
             char_imgs{n} = false(32, 16);
        end
    end
end