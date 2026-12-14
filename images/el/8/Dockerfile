FROM centos:8

# https://stackoverflow.com/questions/70963985/error-failed-to-download-metadata-for-repo-appstream-cannot-prepare-internal
RUN cd /etc/yum.repos.d/ && \
	sed -i 's/mirrorlist/#mirrorlist/g' /etc/yum.repos.d/CentOS-* && \
	sed -i 's|#baseurl=http://mirror.centos.org|baseurl=http://vault.centos.org|g' /etc/yum.repos.d/CentOS-*

# RUN rpm -i 'http://mirror.centos.org/centos/8-stream/BaseOS/x86_64/os/Packages/centos-gpg-keys-8-3.el8.noarch.rpm'
# RUN dnf -y --disablerepo '*' --enablerepo=extras swap centos-linux-repos centos-stream-repos
RUN yum makecache && yum -y install \
	jq \
	git \
	wget \
	curl \
	tar \
	openssl-devel \
	readline-devel \
	libxml2-devel \
	libxslt-devel \
	libevent-devel \
	postgresql-devel \
	mariadb-devel \
	sqlite-devel \
	gcc \
	gcc-c++ \
	kernel-devel \
	cmake make \
	autoconf \
	subversion \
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
	sudo \
	rpm-build \
	epel-release \
	which \
	&& yum clean all

RUN curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain=stable --profile=minimal
RUN echo '. "$HOME/.cargo/env"' >> /etc/profile.local
RUN . /etc/profile.local && rustc --version

ENV TARGET="el:8"
RUN echo "$TARGET" > /etc/version
