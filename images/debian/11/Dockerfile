FROM debian:bullseye

# Bullseye LTS ended on 2026-08-31. Keep its final packages in Debian's
# snapshot archive, allowing frozen metadata while retaining signature checks.
RUN printf '%s\n' \
      'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/20260901T000000Z bullseye main' \
      'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian-security/20260901T000000Z bullseye-security main' \
      'deb [check-valid-until=no] http://snapshot.debian.org/archive/debian/20260901T000000Z bullseye-updates main' \
      > /etc/apt/sources.list

RUN apt-get update -qq && apt-get install -y \
	jq \
	git \
	lsb-release \
	curl \
	pkg-config \
	libssl-dev \
	default-libmysqlclient-dev \
	libpq-dev \
	libsqlite3-0 \
	libevent-dev \
	libcurl4-openssl-dev \
	libxml2-dev \
	libxslt1-dev \
	libreadline-dev \
	subversion \
	zip \
	bzip2 \
	coreutils \
	tar \
	libtool \
	build-essential \
	autoconf \
	libbz2-dev \
	libpng-dev \
	libjpeg-dev \
	libfreetype6-dev \
	apt-transport-https \
	sudo \
	tzdata \
	locales \
	&& apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain=stable --profile=minimal
RUN echo '. "$HOME/.cargo/env"' >> /etc/profile.local
RUN . /etc/profile.local && rustc --version

RUN localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8
ENV LANG=en_US.utf8
ENV TARGET="debian:11"
RUN echo "$TARGET" > /etc/version
