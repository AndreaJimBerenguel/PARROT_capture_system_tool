# Use the official Ubuntu base image
FROM ubuntu:latest

# Set environment variables to avoid user interaction during installation
ENV DEBIAN_FRONTEND=noninteractive

# Add build arguments for local paths
ARG ANDROID_SDK_LOCAL_PATH
ARG MITMPROXY_LOCAL_PATH
ARG ENABLE_MITM=no
ARG AVD_API_LEVEL=35
ENV ANDROID_SDK_LOCAL_PATH=${ANDROID_SDK_LOCAL_PATH}
ENV MITMPROXY_LOCAL_PATH=${MITMPROXY_LOCAL_PATH}
ENV ENABLE_MITM=${ENABLE_MITM}
ENV AVD_API_LEVEL=${AVD_API_LEVEL}

RUN echo "MITMPROXY_LOCAL_PATH value: ${MITMPROXY_LOCAL_PATH}"
RUN echo "ANDROID_SDK_LOCAL_PATH value: ${ANDROID_SDK_LOCAL_PATH}"

# Update the system and install dependencies
RUN apt-get update && apt-get install -y \
    wget \
    tar \
    tcpdump \
    curl \
    unzip \
    python3 \
    python3-pip \
    openjdk-17-jdk -y --no-install-recommends \
    dnsutils \
    iproute2 \
    iptables \
    libpulse0 \
    x11-apps \
    libice6 && \
    rm -rf /var/lib/apt/lists/*

# Download the mitmproxy binary
COPY ${MITMPROXY_LOCAL_PATH} /tmp/mitmproxy.tar.gz

# Extract the binary to check contents
RUN tar -xzf /tmp/mitmproxy.tar.gz -C /tmp/ && \
    ls -l /tmp/ 

# Assuming the structure is correct, move the binaries to /usr/local/bin
RUN mv /tmp/mitmproxy /usr/local/bin/ && \
    mv /tmp/mitmdump /usr/local/bin/ && \
    mv /tmp/mitmweb /usr/local/bin/ && \
    rm -rf /tmp/*

#RUN export DISPLAY=":0"

RUN mkdir -p /opt/android-sdk/cmdline-tools

# Copy the Android SDK from the local path
COPY ${ANDROID_SDK_LOCAL_PATH} /opt/android-sdk/cmdline-tools/commandlinetools-linux-11076708_latest.zip

# Extract the Android SDK
RUN cd /opt/android-sdk/cmdline-tools && \
    unzip commandlinetools-linux-11076708_latest.zip && \
    mv cmdline-tools/ latest/

WORKDIR /opt/android-sdk/cmdline-tools/latest/bin 

RUN yes | ./sdkmanager --update && yes | ./sdkmanager "emulator" "platform-tools" "platforms;android-${AVD_API_LEVEL}" "system-images;android-${AVD_API_LEVEL};google_apis;x86_64"
RUN ./avdmanager create avd -n avd-android-${AVD_API_LEVEL}-withoutplaystore -k "system-images;android-${AVD_API_LEVEL};google_apis;x86_64" --device "pixel_7" --force

WORKDIR /opt/android-sdk/emulator

# Copy start-up script
VOLUME /tmp/.X11-unix:/tmp/.X11-unix

# Copy the start-up script into the container
COPY start.sh /start.sh
RUN chmod +x /start.sh

# Expose ports (default ports: 8080 for HTTP, 8081 for web interface)
EXPOSE 8080 8081

# Run the start-up script
ENTRYPOINT ["/bin/bash"]
CMD ["/start.sh"]