#!/bin/bash

VERSIONS=${VERSIONS-"stable oldstable unstable"}
case `uname -m`
in
    x86_64)
	ARCHS=${ARCHS-"linux/amd64 linux/i386 linux/arm64v8"}
	;;
    aarch64)
	ARCHS=${ARCHS-"linux/arm64/v8 linux/arm/v7"}
	;;
esac

#docker login -u forthy42 <token

for arch in $ARCHS
do
    arch1=$(echo $arch | tr '/' '-')
    for i in $VERSIONS
    do
	case "$i" in
	    stable)
		GCC=gcc-14
		;;
	    unstable)
		GCC=gcc-15
		;;
	    *)
		GCC=gcc
		;;
	esac
	ARCH=${arch#*/}
	case "$ARCH" in
	    arm64*)
		ARCH=arm64
		arch1=arm64
		;;
	esac
	docker build $* --network host --build-arg VERSION=$i --build-arg ARCH=$ARCH --build-arg GCC=$GCC --platform $arch -t forthy42/gforth-builder-$arch1:$i --progress=plain . 2>gforth-builder-$arch1-$i.log
	docker push forthy42/gforth-builder-$arch1:$i
    done
done
