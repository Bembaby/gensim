set -euxo pipefail
git worktree add --detach ../source 8f495e521e06d37a707d21eacdcf6ccbc30d1e13
cd ../source
git diff --check 37f90ec121eb7cd401448a947e80953e0c53ccdc HEAD
python -m pip install 'setuptools<81' wheel
python -m pip install --no-build-isolation visdom
python -m pip install -e '.[test]' flake8
git worktree add --detach ../upstream 37f90ec121eb7cd401448a947e80953e0c53ccdc
(
    cd ../upstream
    python -m pip install -e . 'smart_open==10.0.3'
    if python -m pytest -q gensim/test/test_api.py -k 'test_load_dataset or test_multipart_load' > /tmp/upstream-api.log 2>&1; then
        cat /tmp/upstream-api.log
    else
        grep -F "cannot import name 'smart_open'" /tmp/upstream-api.log
        grep -F "2 failed" /tmp/upstream-api.log
    fi
)
python -m pip install -e . smart_open==6.4.0
python -m pytest -q gensim/test/test_similarities.py -k 'single_query_soft_cosine_uses_full_document_norm or inner_product_with_unrelated_document_terms'
python -m pytest -q gensim/test/test_similarities.py
flake8 --ignore E12,W503 --max-line-length 120 --show-source gensim/similarities/termsim.py gensim/test/test_similarities.py
OPENBLAS_NUM_THREADS=1 python -m pytest -q gensim/test > /tmp/gensim-tests.txt 2>&1 || { tail -70 /tmp/gensim-tests.txt; exit 1; }
tail -15 /tmp/gensim-tests.txt
