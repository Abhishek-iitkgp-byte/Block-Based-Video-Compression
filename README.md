# Block-Based Video Compression System

## Overview

This project implements a block-based video compression system in **MATLAB**, demonstrating the fundamental concepts of transform-based video coding. The implementation combines motion estimation, intra/inter prediction, transform coding, quantization, entropy-based bit estimation, and frame reconstruction to evaluate compression efficiency and reconstructed video quality.

---

## Features

- Motion Estimation using Sum of Absolute Differences (SAD)
- Intra and Inter Prediction
- 32×32 Discrete Cosine Transform (DCT) and Inverse DCT (IDCT)
- Quantization and Dequantization
- Zig-Zag Scanning
- Run-Length Encoding (RLE)
- Entropy-based Bit Estimation
- Deblocking Filter
- Rate-Distortion (RD) Analysis
- Peak Signal-to-Noise Ratio (PSNR) Evaluation

---

## Compression Flow

```
Input Video
      ↓
Frame Division
      ↓
Motion Estimation
      ↓
Intra / Inter Prediction
      ↓
Residual Generation
      ↓
32×32 DCT
      ↓
Quantization
      ↓
Zig-Zag Scan
      ↓
Run-Length Encoding
      ↓
Entropy-based Bit Estimation
      ↓
Dequantization
      ↓
32×32 IDCT
      ↓
Frame Reconstruction
      ↓
Deblocking Filter
      ↓
PSNR & Rate-Distortion Analysis
```

---

## Experimental Results

| Quantization Parameter (QP) | Average PSNR (dB) | Average BPP |
|----------------------------:|------------------:|------------:|
| 5  | 41.29 | 2.59 |
| 10 | 38.63 | 1.70 |
| 20 | 35.18 | 0.96 |
| 30 | 33.14 | 0.63 |
| 40 | 31.76 | 0.45 |

---

## Performance

As the Quantization Parameter (QP) increases:

- Compression efficiency improves (lower Bits Per Pixel).
- Reconstructed video quality decreases (lower PSNR).
- The Rate-Distortion curve illustrates the trade-off between bitrate and reconstruction quality.

---

## Results

### PSNR vs QP and Rate-Distortion Curve

![Results](PSNRvsQp%20and%20Rate_Distortion_Curve.png)

---

## Requirements

- MATLAB
- Image Processing Toolbox

---

## Running the Project

1. Place `input.mp4` in the project directory.
2. Open `Video_Compression.m` in MATLAB.
3. Run the script.
4. The program generates:
   - Average PSNR
   - Bits Per Pixel (BPP)
   - Rate-Distortion Curve
   - Reconstructed video frames

---

## Repository

GitHub Repository:

https://github.com/Abhishek-iitkgp-byte/Block-Based-Video-Compression

---

## Author

**Abhishek Sharma**  
Indian Institute of Technology Kharagpur
