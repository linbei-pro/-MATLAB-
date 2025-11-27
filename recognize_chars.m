%%======================字符识别============================

function char_result = recognize_chars(char_imgs)
    char_result = [];
    
    % 模板文件夹路径
    template_folder = '字符模板(4020)\';
    
    % ================== 汉字识别（第一个字符） ==================
    chinese_chars = {'藏','川','鄂','甘','赣','港','桂','贵','黑','沪','吉','京','津','晋','辽','鲁','蒙','闽','青','琼','陕','苏','台','皖','湘','新','渝','豫','粤','云','浙'};
    
    Char_1 = char_imgs{1}; % 从输入参数获取第一个字符
    
    if ~isempty(Char_1) && any(Char_1(:)) % 确保不是全空
        best_score = inf;
        best_char = '?';
        
        for j = 1:length(chinese_chars)
            char_name = chinese_chars{j};
            template_path = fullfile(template_folder, [char_name, '.bmp']);
            
            if exist(template_path, 'file')
                try
                    Template = imread(template_path);
                    if islogical(Template)
                        Template_bw = Template;
                    else
                        if size(Template, 3) == 3, Template = rgb2gray(Template); end
                        if ~isinteger(Template), Template = im2uint8(Template); end
                        Template_bw = imbinarize(Template);
                    end
                    Template_resized = imresize(Template_bw, [32, 16], 'nearest');
                    
                    if isequal(size(Char_1), size(Template_resized))
                        if ~islogical(Char_1), Char_1_bw = imbinarize(Char_1); else, Char_1_bw = Char_1; end
                        if ~islogical(Template_resized), Template_resized_bw = imbinarize(Template_resized); else, Template_resized_bw = Template_resized; end
                        
                        Differ = abs(double(Char_1_bw) - double(Template_resized_bw));
                        score = sum(Differ(:));
                        
                        if score < best_score
                            best_score = score;
                            best_char = char_name;
                        end
                    end
                catch
                end
            end
        end
        char_result = [char_result, best_char];
    else
        char_result = [char_result, '?'];
    end
    
    % ================== 字母数字识别（第2-7个字符） ==================
    alphanum_chars = {'0','1','2','3','4','5','6','7','8','9','A','B','C','D','E','F','G','H','J','K','L','M','N','P','Q','R','S','T','U','V','W','X','Y','Z'};
    
    for i = 2:7
        if i <= length(char_imgs)
            char_img = char_imgs{i};
        else
            char_img = false(32,16);
        end
        
        if ~isempty(char_img) && any(char_img(:))
            best_score = inf;
            best_char = '?';
            
            for j = 1:length(alphanum_chars)
                char_name = alphanum_chars{j};
                template_path = fullfile(template_folder, [char_name, '.bmp']);
                
                if exist(template_path, 'file')
                    try
                        Template = imread(template_path);
                        if islogical(Template)
                            Template_bw = Template;
                        else
                            if size(Template, 3) == 3, Template = rgb2gray(Template); end
                            if ~isinteger(Template), Template = im2uint8(Template); end
                            Template_bw = imbinarize(Template);
                        end
                        Template_resized = imresize(Template_bw, [32, 16], 'nearest');
                        
                        if isequal(size(char_img), size(Template_resized))
                            if ~islogical(char_img), char_img_bw = imbinarize(char_img); else, char_img_bw = char_img; end
                            if ~islogical(Template_resized), Template_resized_bw = imbinarize(Template_resized); else, Template_resized_bw = Template_resized; end
                            
                            Differ = abs(double(char_img_bw) - double(Template_resized_bw));
                            score = sum(Differ(:));
                            
                            if score < best_score
                                best_score = score;
                                best_char = char_name;
                            end
                        end
                    catch
                    end
                end
            end
            char_result = [char_result, best_char];
        else
            char_result = [char_result, '?'];
        end
    end
end