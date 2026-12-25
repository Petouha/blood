git init -q app; git init -q app/sub
git -C app/sub commit -q --allow-empty -m one
git -C app add sub; git -C app commit -q -m add
git -C app/sub commit -q --allow-empty -m two
