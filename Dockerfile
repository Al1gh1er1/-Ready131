FROM runpod/worker-comfyui:5.5.1-base

# Установка кастомных нод в одном RUN для лучшего кеширования
RUN comfy node install --exit-on-fail https://github.com/chflame163/ComfyUI_LayerStyle_Advance.git --mode remote && \
    comfy node install --exit-on-fail https://github.com/1038lab/ComfyUI-QwenVL.git --mode remote

# Загрузка всех моделей в одном RUN для лучшего кеширования
# Base Model (high / low noise) -> ComfyUI/models/unet
RUN comfy model download --url "BASE_MODEL_HIGH_URL" \
        --relative-path models/unet \
        --filename BASE_MODEL_HIGH_FILENAME && \
    comfy model download --url "BASE_MODEL_LOW_URL" \
        --relative-path models/unet \
        --filename BASE_MODEL_LOW_FILENAME && \

    # CLIP (Text Encoder) -> ComfyUI/models/text_encoders
    comfy model download --url "TEXT_ENCODER_1_URL" \
        --relative-path models/text_encoders \
        --filename TEXT_ENCODER_1_FILENAME && \
    comfy model download --url "TEXT_ENCODER_2_URL" \
        --relative-path models/text_encoders \
        --filename TEXT_ENCODER_2_FILENAME && \

    # VAE -> ComfyUI/models/vae
    comfy model download --url "VAE_MODEL_URL" \
        --relative-path models/vae \
        --filename VAE_MODEL_FILENAME && \

    # Clip Vision -> ComfyUI/models/clip_vision
    comfy model download --url "CLIP_VISION_MODEL_URL" \
        --relative-path models/clip_vision \
        --filename CLIP_VISION_MODEL_FILENAME && \

    # Qwen3 VL модели -> ComfyUI/models/qwen3_vl (создадим поддиректорию)
    mkdir -p /comfyui/models/qwen3_vl && \
    comfy model download --url "QWEN3_VL_MODEL_1_URL" \
        --relative-path models/qwen3_vl \
        --filename QWEN3_VL_MODEL_1_FILENAME && \
    comfy model download --url "QWEN3_VL_MODEL_2_URL" \
        --relative-path models/qwen3_vl \
        --filename QWEN3_VL_MODEL_2_FILENAME

# (при необходимости добавьте ещё comfy model download для других Qwen3 VL моделей)

# Опционально: очистка кеша для уменьшения размера образа
RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
