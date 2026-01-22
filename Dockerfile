FROM runpod/worker-comfyui:5.5.1-base

# Установка всех кастомных нод в одном RUN для лучшего кеширования
RUN comfy node install --exit-on-fail https://github.com/chflame163/ComfyUI_LayerStyle_Advance.git --mode remote && \
    comfy node install --exit-on-fail https://github.com/1038lab/ComfyUI-QwenVL.git --mode remote

# Загрузка всех моделей в одном RUN для лучшего кеширования
RUN \
    #######################################################################
    # Base Model (high / low noise) -> ComfyUI/models/unet
    #######################################################################
    comfy model download --url "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/Wan2.1-Unet-High.safetensors" \
        --relative-path models/unet \
        --filename Wan2.1-Unet-High.safetensors && \
    comfy model download --url "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/Wan2.1-Unet-Low.safetensors" \
        --relative-path models/unet \
        --filename Wan2.1-Unet-Low.safetensors && \

    #######################################################################
    # CLIP (Text Encoders) -> ComfyUI/models/text_encoders
    # (берём два основных файла из split_files/text_encoders)
    #######################################################################
    comfy model download --url "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/text_encoder_1.safetensors" \
        --relative-path models/text_encoders \
        --filename Wan2.1-text_encoder_1.safetensors && \
    comfy model download --url "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/text_encoder_2.safetensors" \
        --relative-path models/text_encoders \
        --filename Wan2.1-text_encoder_2.safetensors && \

    #######################################################################
    # VAE -> ComfyUI/models/vae
    #######################################################################
    comfy model download --url "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/vae/vae.safetensors" \
        --relative-path models/vae \
        --filename Wan2.1-vae.safetensors && \

    #######################################################################
    # Clip Vision -> ComfyUI/models/clip_vision
    #######################################################################
    comfy model download --url "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/clip_vision/clip_vision.safetensors" \
        --relative-path models/clip_vision \
        --filename Wan2.1-clip_vision.safetensors && \

    #######################################################################
    # Uncensored Qwen3 VL модели -> ComfyUI/models/qwen3_vl
    # (берём две основные версии как пример, можешь добавить больше)
    #######################################################################
    mkdir -p /comfyui/models/qwen3_vl && \
    comfy model download --url "https://huggingface.co/prithivMLmods/Qwen3-VL-8B-Uncensored-GGUF/resolve/main/Qwen3-VL-8B-Uncensored-Q4_K_M.gguf" \
        --relative-path models/qwen3_vl \
        --filename Qwen3-VL-8B-Uncensored-Q4_K_M.gguf && \
    comfy model download --url "https://huggingface.co/prithivMLmods/Qwen3-VL-2B-Uncensored-GGUF/resolve/main/Qwen3-VL-2B-Uncensored-Q4_K_M.gguf" \
        --relative-path models/qwen3_vl \
        --filename Qwen3-VL-2B-Uncensored-Q4_K_M.gguf

# Опционально: очистка кеша для уменьшения размера образа
RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
