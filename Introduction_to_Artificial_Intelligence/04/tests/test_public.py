import numpy as np
from copy import deepcopy
import pytest

from solution_04 import MCTS_Node, IntegerDomainEnv, add_rollout

np.random.seed(100)

@pytest.mark.parametrize(
    "w, l, max_env_steps",
    [
        (3, -3, 10000),
        (-3, 3, 10000),
        (3, -3, 5000),
        (-3, 3, 5000),
        (4, -4, 3000),
        (-5, 5, 10000),
        (5, -5, 3000),
        (-5, 5, 3000),
        (-6, 6, 10000),
        (9, -9, 10000),
    ]
)
def test_full_mcts(w, l, max_env_steps):

    ok = 0.0
    all = 0.0
    MCTS_Node.num_nodes = 0
    env = None

    node_0 = MCTS_Node()

    for i in range(5):
        env = IntegerDomainEnv(winning_state=w, loosing_state=l, budget=max_env_steps)
        root = deepcopy(node_0)

        do_more_rollouts = True
        while(do_more_rollouts):
            do_more_rollouts = add_rollout(root, env, max_env_steps)

        child_left = root.children[-1]
        child_right = root.children[1]
        
        if w < l:
            if (child_left.Q/child_left.n) >= (child_right.Q/child_right.n):
                ok += 1.0
        else:
            if (child_left.Q/child_left.n) <= (child_right.Q/child_right.n):
                ok += 1.0

        all += 1.0

    # Check if the best decision is made most of the time
    assert ok/all > 0.5

    # Visitation counts must match at the root
    assert root.children[-1].n + root.children[1].n == root.n

    # Go from the root to a leaf
    # Along this trajectory n for node must always be >= than its child's
    node = root
    while node is not None:
        child = node.children[-1]
        if child is not None:
            assert node.n >= child.n
            node = child
        else:
            break

    node = root
    while node is not None:
        child = node.children[1]
        if child is not None:
            assert node.n >= child.n
            node = child
        else:
            break

    root.print_ascii_tree()

    del env
    del node_0
    del root

