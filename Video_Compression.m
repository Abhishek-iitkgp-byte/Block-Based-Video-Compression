clc; clear; close all;

%% 1. PARAMETERS & SETUP
blockSize = 32;
searchRange = 4;
GOP = 30; % I-frame every 30 frames
Qp_values = [5, 10, 20, 30, 40]; 
tic;
% Ensure this path is correct for your system
videoPath = 'C:\Users\Abhishek Sharma\OneDrive\Desktop\Multimedia\Video compression\input\input.mp4';
videoObj = VideoReader(videoPath);

fprintf("Loading frames into memory...\n");
frames = {};
while hasFrame(videoObj)
    frame = readFrame(videoObj);
    frames{end+1} = double(rgb2gray(frame));
end
numFrames = length(frames);
[h_orig, w_orig] = size(frames{1});
h = h_orig - mod(h_orig, blockSize);
w = w_orig - mod(w_orig, blockSize);

avg_psnr_list = [];
avg_bpp_list = [];

% Create DCT Matrix using custom formula
C = create_dct_matrix(blockSize);
% Optimization: Pre-calculate zigzag order to avoid slow loops
zigzag_map = create_zigzag_map(blockSize);

%% 2. MAIN QP LOOP
for q_idx = 1:length(Qp_values)
    Qp = Qp_values(q_idx);
    tic; % Start running time measurement
    fprintf("\nProcessing Qp = %d...\n", Qp);
    
    total_bits = 0;
    total_psnr = 0;
    frame_count = 0;
    reference_frame = frames{1}(1:h, 1:w); 
    
    for k = 2:numFrames
        current_frame = frames{k}(1:h, 1:w);
        reconstructed_frame = zeros(h,w);
        
        % Mode Decision: I-frame or P-frame
        if mod(k, GOP) == 0, mode = 'I'; else, mode = 'P'; end
        
        for i = 1:blockSize:h
            for j = 1:blockSize:w
                curr_block = current_frame(i:i+blockSize-1, j:j+blockSize-1);
                
                if strcmp(mode, 'I')
                    pred = mean(curr_block(:)) * ones(blockSize);
                    residual = curr_block - pred;
                else
                    % Optimized Motion estimation
                    [dx, dy] = motion_estimation_fast(curr_block, reference_frame, i, j, blockSize, searchRange);
                    predicted_block = reference_frame(i+dx:i+dx+blockSize-1, j+dy:j+dy+blockSize-1);
                    
                    % Inter vs Intra Mode Decision
                    inter_res = curr_block - predicted_block;
                    intra_pred = mean(curr_block(:)) * ones(blockSize);
                    intra_res = curr_block - intra_pred;
                    
                    if sum(abs(inter_res(:))) < sum(abs(intra_res(:)))
                        pred = predicted_block; residual = inter_res;
                    else
                        pred = intra_pred; residual = intra_res;
                    end
                end
                
                % Transform, Quantize, Reconstruct
                dct_block = C * residual * C';
                q_block = round(dct_block / Qp);
                
                % Bit Estimation (Zigzag -> RLE -> Huffman Approximation)
                zz = q_block(zigzag_map); % Optimized mapping
                rle_data = rle_encode(zz);
                total_bits = total_bits + estimate_huffman_bits(rle_data);
                
                deq_block = q_block * Qp;
                reconstructed_frame(i:i+blockSize-1, j:j+blockSize-1) = pred + (C' * deq_block * C);
            end
        end
        
        reconstructed_frame = min(max(reconstructed_frame, 0), 255);
        reconstructed_frame = deblocking_filter(reconstructed_frame, blockSize, 10); %
        
        % Visualization (Comment these out for maximum speed)
        imshow(uint8(reconstructed_frame)); 
        title(sprintf('Frame %d | Qp %d', k, Qp));
        drawnow;

        % PSNR Calculation
        mse = mean((current_frame(:) - reconstructed_frame(:)).^2);
        total_psnr = total_psnr + 10*log10(255^2/(mse + eps));
        frame_count = frame_count + 1;
        reference_frame = reconstructed_frame;
    end
    
    avg_psnr_list(end+1) = total_psnr / frame_count;
    avg_bpp_list(end+1) = total_bits / (numFrames * h * w);
    
    elapsedTime = toc; % End running time measurement
    fprintf("Qp %d Finished | Avg PSNR: %.2f | Time: %.2f s\n", Qp, avg_psnr_list(end), elapsedTime);
    fprintf("Qp %d Finished | Avg BPP: %.2f | Time: %.2f s\n", Qp, avg_bpp_list(end), elapsedTime);
end

%% 3. PLOTS
figure;
subplot(2,1,1);
plot(Qp_values, avg_psnr_list, '-bo', 'LineWidth', 1.5);
xlabel('Qp'); ylabel('Avg PSNR (dB)'); title('PSNR vs Qp'); grid on;

subplot(2,1,2);
plot(avg_bpp_list, avg_psnr_list, '-ro', 'LineWidth', 1.5);
xlabel('Bits Per Pixel (bpp)'); ylabel('Avg PSNR (dB)'); title('Rate-Distortion Curve'); grid on;

%% --- LOCAL FUNCTIONS ---
myTime=toc;
fprintf('The code took %.2f seconds to finish.\n', myTime);
function C = create_dct_matrix(N) %
    C = zeros(N);
    for u = 0:N-1
        alpha = sqrt(2/N); if u == 0, alpha = sqrt(1/N); end
        for x = 0:N-1
            C(u+1,x+1) = alpha * cos(((2*x+1)*u*pi)/(2*N));
        end
    end
end

function [bdx, bdy] = motion_estimation_fast(curr, ref, x, y, bSize, sRange)
    min_sad = inf; bdx = 0; bdy = 0;
    [H, W] = size(ref);
    for dx = -sRange:sRange
        rx = x + dx;
        if rx < 1 || rx+bSize-1 > H, continue; end
        for dy = -sRange:sRange
            ry = y + dy;
            if ry < 1 || ry+bSize-1 > W, continue; end
            sad = sum(abs(curr - ref(rx:rx+bSize-1, ry:ry+bSize-1)), 'all');
            if sad < min_sad
                min_sad = sad; bdx = dx; bdy = dy;
            end
        end
    end
end

function map = create_zigzag_map(N)
    block = reshape(1:N*N, N, N); zz = [];
    for s = 0:(2*N-2)
        if mod(s, 2) == 0
            for i = s:-1:0
                j = s - i;
                if i < N && j < N, zz(end+1) = block(i+1, j+1); end
            end
        else
            for i = 0:s
                j = s - i;
                if i < N && j < N, zz(end+1) = block(i+1, j+1); end
            end
        end
    end
    map = zz';
end

function rle = rle_encode(zz) %
    if isempty(zz), rle = []; return; end
    val = zz(1); count = 1; rle = [];
    for k = 2:length(zz)
        if zz(k) == val, count = count + 1;
        else, rle = [rle; val, count]; val = zz(k); count = 1; end
    end
    rle = [rle; val, count];
end

function bits = estimate_huffman_bits(rle_data) %
    if isempty(rle_data), bits = 0; return; end
    symbols = rle_data(:);
    unique_syms = unique(symbols);
    counts = histcounts(symbols, [unique_syms; max(unique_syms)+1]);
    probs = counts / sum(counts);
    entropy = -sum(probs .* log2(probs + eps));
    bits = ceil(entropy * length(symbols));
end

function filtered = deblocking_filter(frame, bSize, threshold) %
    [h, w] = size(frame); filtered = frame;
    for i = bSize+1:bSize:h
        for j = 1:w
            if abs(frame(i,j) - frame(i-1,j)) > threshold
                avg = (frame(i,j) + frame(i-1,j))/2;
                filtered(i,j) = avg; filtered(i-1,j) = avg;
            end
        end
    end
    for j = bSize+1:bSize:w
        for i = 1:h
            if abs(frame(i,j) - frame(i,j-1)) > threshold
                avg = (frame(i,j) + frame(i,j-1))/2;
                filtered(i,j) = avg; filtered(i,j-1) = avg;
            end
        end
    end
end
