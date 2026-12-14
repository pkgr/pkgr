FROM quay.io/centos/centos:stream10

RUN yum makecache && yum -y --allowerasing install \
	jq \
	git \
	wget \
	tar \
	openssl-devel \
	libxml2-devel \
	libxslt-devel \
	libevent-devel \
	postgresql-devel \
	sqlite-devel \
	gcc \
	gcc-c++ \
	cmake make \
	autoconf \
	zip \
	file \
	patch \
	bzip2-devel \
	bzip2 \
	libicu-devel \
	libtool \
	libpng-devel \
	libjpeg-devel \
	freetype-devel \
	automake \
	libtool \
	curl-devel \
	curl \
	sudo \
	rpm-build \
	which \
	kernel-devel \
	readline-devel \
	postgresql-devel \
	yum-utils \
	&& dnf config-manager --set-enabled crb && yum -y install mariadb-devel \
	&& yum clean all

RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain=stable --profile=minimal
RUN echo '. "$HOME/.cargo/env"' >> /etc/profile.local
RUN . /etc/profile.local && rustc --version

ENV TARGET="el:10"
RUN echo "$TARGET" > /etc/version
