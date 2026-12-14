FROM ubuntu:20.04
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get -qq update && apt-get install -y \
	jq \
	git \
	wget \
	lsb-release \
	python \
	curl \
	libssl1.1 \
	libmysqlclient-dev \
	libpq-dev \
	pkg-config \
	libsqlite3-0 \
	libevent-dev \
	libssl-dev \
	libxml2-dev \
	libcurl4-openssl-dev \
	libxslt1-dev \
	libicu-dev \
	libreadline-dev \
	build-essential \
	subversion \
	zip \
	coreutils \
	tar \
	autoconf \
	libbz2-dev \
	bzip2 \
	libtool \
	libpng-dev \
	libjpeg-dev \
	libfreetype6-dev \
	apt-transport-https \
	sudo \
	tzdata \
	locales \
	libmagickwand-dev \
	libsqlite3-dev \
	&& apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain=stable --profile=minimal
RUN echo '. "$HOME/.cargo/env"' >> /etc/profile.local
RUN . /etc/profile.local && rustc --version

RUN localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8
ENV LANG=en_US.utf8
ENV TARGET="ubuntu:20.04"
RUN echo "$TARGET" > /etc/version
