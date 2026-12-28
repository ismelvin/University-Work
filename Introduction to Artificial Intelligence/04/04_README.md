# Readme for Coding Assignment 04

## General Instructions

To obtain the code for this assignment, you will need to fetch and pull new commits from git@git.tu-berlin.de:lis-public/ai-course-student-ss26.git. Please refer to the instructions in [`00_README.md`](https://isis.tu-berlin.de/pluginfile.php/3901247/mod_resource/content/1/README.pdf).

As always, only modify the file `solution_??.py`. And even in `solution_??.py`, only modify what the functions do - don't change the function's names. **DO NOT** import packages other than the ones already in the script.

Remember to activate your virtual environment first. Dependencies from the previous assignment should work for this one too. You may need to install the `rich` library.
```bash
uv pip install rich
```

Write your code only between `### BEGIN SOLUTION` and `### END SOLUTION` and remember to **replace** the line `raise NotImplementedError` with your code. Forgetting this may result in an exception and a grade of 0, even if your solution is correct:

```python
### BEGIN SOLUTION
#raise NotImplementedError << REMEMBER TO COMMENT OUT!

# Your code
a = b + c

### END SOLUTION
```

You can run tests by changing directory to the task folder `??`, and then simply typing `python3 -m pytest`. If you haven't yet, you will need to install pytest first. Please refer to the detailed setup-related instructions in `00_README.md`.

## Monte-Carlo Tree Search (MCTS, UCT)

In this coding assignment you will implement the Mone Carlo Tree Search (MCTS) algorithm: you have to estimate $Q(a) = E[r|a_0 = a]$ using UCT with UCB1 and $\beta=2$ as policy. For this, you will need to build a decision tree, start at the root node after each `reset`, then use UCT to decide which parts of the tree to explore and expand, until you meet a terminal node (win or lose). Finally, you need to update all nodes along the path once the episode is finished.

You are provided with the code for the environment `IntegerDomainEnv`. Note that the true state of the `env` is not visible to you (observations are always 0), but you get a numeric reward `r` for each action using `env.step()`. The environment can also only be queried up to a certain number of times. Any query beyond this limit results in an Exception being thrown.

You are provided with the class `MCTS_Node` which represents a node and can be used to build a tree. This class consists of several methods, including the following helper methods that may help you while coding your solution:
 - `__str__()`: Get a description of a node using `print(node)`.
 - `__repr__()`: Same functionality as above, but by entering the variable name of the node in the REPL.
 - `print_ascii_tree()`: You can print a subtree starting at `node` using `node.print_ascii_tree()`. This prints the subtree on the console using colored fonts. For debugging your code, it may be useful to start the debugger and print the entire tree using `root.print_ascii_tree()` at each iteration to see how the tree is being built. Here is an example of how this ascii tree can look (This tree was built using the code in the main block of `solution_04.py`):
 ```
 # Check the code of print_ascii_tree() to see how this tree is built.

[Q=14.00, n=45, id=node_0]
├── (-1) [Q=16.00, n=33, id=node_20]
│   ├── (-1) [Q=9.00, n=12, id=node_22]
│   │   ├── (-1) [Q=4.00, n=4, id=node_27]
│   │   │   ├── (-1) [Q=1.00, n=1, id=node_32]
│   │   │   └── (1) [Q=2.00, n=2, id=node_37]
│   │   │       └── (-1) [Q=1.00, n=1, id=node_39]
│   │   └── (1) [Q=3.00, n=4, id=node_28]
│   │       ├── (-1) [Q=1.00, n=2, id=node_30]
│   │       │   └── (-1) [Q=0.00, n=1, id=node_41]
│   │       └── (1) [Q=1.00, n=1, id=node_34]
│   └── (1) [Q=7.00, n=11, id=node_23]
│       ├── (-1) [Q=4.00, n=4, id=node_31]
│       │   ├── (-1) [Q=1.00, n=1, id=node_35]
│       │   └── (1) [Q=2.00, n=2, id=node_36]
│       │       └── (-1) [Q=1.00, n=1, id=node_38]
│       └── (1) [Q=3.00, n=3, id=node_33]
└── (1) [Q=-2.00, n=12, id=node_21]
    ├── (-1) [Q=-1.00, n=3, id=node_24]
    │   ├── (-1) [Q=-1.00, n=1, id=node_26]
    │   └── (1) [Q=-1.00, n=1, id=node_40]
    └── (1) [Q=0.00, n=2, id=node_25]
        └── (-1) [Q=-1.00, n=1, id=node_29]
```

Your tasks for this assignment are to implement the following functions. Please refer to the comments in the code for details:
- `MCTS_Node.make_decision()`: Use UCB (based on Q, n) to choose the best action.
- `add_rollout()`: Performs a single rollout in a Monte Carlo Tree Search (MCTS) starting from the given root node.

Note: For this assignment, there is only a single test function, and so points are not specified for the individual functions that you need to implement.
