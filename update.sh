#!/bin/zsh

function check-update() {
	# IMAGE_URLS=$(docker compose ps --format json | jq | grep Image | sed -e 's/.*Image": "//' -e 's/",//')
	IMAGE_URLS=$(grep image compose.yaml | grep -v '#' | sed -e 's/.*image: //; s/\n/ /g; s/"//g')
	UPDATED=0
	for IMAGE_URL in ${(f)IMAGE_URLS}; do
		if docker pull $IMAGE_URL | grep -q 'Pull complete'; then
			UPDATED=1
		fi
	done

	if [ "$UPDATED" = "1" ]; then
		echo "\t updating $1"
		docker compose up --force-recreate --remove-orphan -d
	fi
}

for d in $(command ls | grep -v sh); do
	pushd $d
	echo "***** checking updates for $d *****"
	check-update $d
	popd
done
