git init -q app; printf 'aaaa\n' > app/f; git -C app add f; git -C app commit -q -m one
sleep 2; touch app/other; git -C app add other   # the index is now newer than f
printf 'bbbb\n' > new; touch -r app/f new; cp -p new app/f
