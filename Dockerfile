FROM golang:1.25-alpine

ENV GOPRIVATE="github.com/Out-Of-India-Theory"

RUN apk add --no-cache \
    git \
    chromium \
    curl \
    fontconfig \
    ttf-freefont \
    unzip \
    && ln -sf /usr/bin/chromium-browser /usr/bin/google-chrome

# Create font directory
RUN mkdir -p /usr/share/fonts/noto

# Download only the specific fonts you need
WORKDIR /usr/share/fonts/noto

# Download required fonts
RUN curl -L -o NotoSansTamil-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansTamil/NotoSansTamil-Regular.ttf

# Telugu Light
RUN curl -L -o NotoSansTelugu-Light.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansTelugu/NotoSansTelugu-Light.ttf

# Devanagari (Hindi, Marathi)
RUN curl -L -o NotoSansDevanagari-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansDevanagari/NotoSansDevanagari-Regular.ttf

# Malayalam
RUN curl -L -o NotoSansMalayalam-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansMalayalam/NotoSansMalayalam-Regular.ttf

# Bengali
RUN curl -L -o NotoSansBengali-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansBengali/NotoSansBengali-Regular.ttf

# Kannada
RUN curl -L -o NotoSansKannada-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansKannada/NotoSansKannada-Regular.ttf

# Gurmukhi (Punjabi)
RUN curl -L -o NotoSansGurmukhi-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansGurmukhi/NotoSansGurmukhi-Regular.ttf

# Oriya (Odia). Assamese (as) reuses the Bengali font above.
RUN curl -L -o NotoSansOriya-Regular.ttf https://github.com/googlefonts/noto-fonts/raw/main/hinted/ttf/NotoSansOriya/NotoSansOriya-Regular.ttf

# Rebuild font cache
RUN fc-cache -f -v

RUN go env -w GOPRIVATE="github.com/Out-Of-India-Theory"

COPY . /go/src/github.com/Out-Of-India-Theory/helper-service

WORKDIR /go/src/github.com/Out-Of-India-Theory/helper-service

RUN echo $GOPRIVATE

# The token is mounted as a secret and the git config is removed in the same
# step, so it never lands in a layer or in the image history.
RUN --mount=type=secret,id=gh_token \
    git config --global url."https://oit-devops:$(cat /run/secrets/gh_token)@github.com".insteadOf "https://github.com" \
    && go mod tidy \
    && go mod download \
    && rm -f /root/.gitconfig

RUN GOOS=linux GOARCH=arm64 go build -o main .

EXPOSE 8080

CMD ["./main"]
