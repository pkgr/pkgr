FROM registry.suse.com/bci/bci-base:16.0

RUN zypper install --force-resolution -y \
	jq \
	gcc \
	automake \
	gdbm-devel \
	libffi-devel \
	libopenssl-devel \
	ncurses-devel \
	readline-devel \
	zlib-devel \
	autoconf \
	zip \
	file \
	patch \
	# zlib \
	xz \
	gzip \
	gawk \
	gcc-c++ \
	wget \
	make \
	curl \
	pkg-config \
	libevent-devel \
	libcurl-devel \
	libxml2-devel \
	libxslt-devel \
	ca-certificates \
	libtool \
	bzip2 \
	libbz2-devel \
	# libjpeg-devel \
	# libpng-devel \
	libicu-devel \
	freetype2-devel \
	postgresql-devel \
	postgresql-server-devel \
	openssh \
	git \
	rpm-build \
	sudo \
	# kernel-devel \
	# libmysqlclient-devel \
	sqlite3-devel \
	&& zypper clean

RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain=stable --profile=minimal
RUN echo '. "$HOME/.cargo/env"' >> /etc/profile.local
RUN . /etc/profile.local && rustc --version

RUN ln -s /bin/true /usr/bin/logger
ENV TARGET="sles:16"
RUN echo "$TARGET" > /etc/version
