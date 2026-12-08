set -euxo pipefail
git worktree add --detach ../source 37f90ec121eb7cd401448a947e80953e0c53ccdc
cd ../source
python -m pip install -e . pytest testfixtures
python - <<'PY'
import math
from scipy.sparse import eye
from gensim.similarities import SoftCosineSimilarity, SparseTermSimilarityMatrix
idx = SoftCosineSimilarity([[(0, 1.), (2, 10.)], []], SparseTermSimilarityMatrix(eye(3,format="csc")))
single, batch = idx[[(0, 1.)]], idx[[[(0, 1.)]]][0]
print("Single, batch, analytical:", single, batch, 1/math.sqrt(101))
assert single[0] == 1 and math.isclose(batch[0], 1/math.sqrt(101), rel_tol=1e-6)
PY
