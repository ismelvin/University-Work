from __future__ import annotations
from abc import ABC, abstractmethod
import numpy as np
from copy import deepcopy
from rich.tree import Tree
from rich.console import Console
import pathlib


class Env(ABC):
    """
    Abstract black-box simulator class
    """
    @abstractmethod
    def reset(self):
        """
        Reset using initial state distribution
        """
        raise NotImplementedError

    @abstractmethod
    def getNumActions(self):
        """
        Get number of possible discrete actions
        """
        raise NotImplementedError

    @abstractmethod
    def step(self, a):
        """
        Perform step using action a
        """
        raise NotImplementedError

class IntegerDomainEnv(Env):
    """
    Integer domain simulator
    """

    def __init__(
        self,
        winning_state,
        loosing_state,
        maximum_steps_per_episode=None,
        budget=10_000
    ):
        self.counter = 0
        self.winning_state = winning_state
        self.loosing_state = loosing_state
        self.maximum_steps_per_episode=maximum_steps_per_episode
        self.budget=budget

        self.reached_terminal = None
        self.reset()

    def getNumActions(self):
        return 2

    def reset(self):
        # unlock
        self.reached_terminal = False
        self.steps_current_episode = 0
        # initial state distribution
        self.state = np.random.randint(low=-3, high=4)

        # no observations
        y = 0

        return y

    def step(self, a):
        assert a in [-1, 1], "Action must be -1 or 1"

        if self.counter > self.budget:
            raise Exception(f"Maximum number of simulator steps exceeded: {self.counter}")

        self.counter += 1
        self.steps_current_episode += 1
        assert not self.reached_terminal, "Terminal state reached"

        self.state += a

        # no observations
        y = 0

        # case 1: terminal state reached
        if (
            self.state == self.winning_state
        ) or (
            self.state == self.loosing_state
        ):
            self.reached_terminal = True
            done = True

            if self.state == self.winning_state:
                r = 1.0
            if self.state == self.loosing_state:
                r = -1.0

            return (r, y, done)

        # case 2: no terminal state, but maximum_steps_per_episode reached
        if self.maximum_steps_per_episode:
            if self.steps_current_episode >= self.maximum_steps_per_episode:
                done = True
                r = 0.0
                return (r, y, done)

        # case 3: neither terminal state nor maximum_steps_per_episode reached
        done = False
        r = 0.0

        return (r, y, done)
    
    def get_counter(self):
        return self.counter
    
def random_policy(y=None):
    """
    Random action, ignore y
    """
    if np.random.rand() < 0.5:
        return 1
    return -1

class MCTS_Node:

    # This class attribute is used to create unique names for each node
    num_nodes = 0

    def __init__(
            self, 
            parent:MCTS_Node=None, 
            ) -> None:
        self.parent = parent                # reference to parent node
        self.children = {-1: None, 1: None} # dict to hold references to child nodes - keys are actions
        self.Q = 0                          # Return value for this node
        self.n = 0                          # Visitation count for this node

        # Assign a unique name to each node (to help with debugging)
        self.id = f"node_{MCTS_Node.num_nodes}"
        MCTS_Node.num_nodes +=1

    # Helper method
    def __str__(self) -> None:
        """
        Prints useful information about the node with `print()`
        """
        return f"[Q={self.Q}, n={self.n}, parent={'None' if self.parent is None else self.parent.id}, id={self.id})"
    
    # Helper method
    def __repr__(self):
        """
        Typing these commands in the Python REPL prints useful information about the node.
            ```
            node = MCTS_Node(...)
            node  # press enter
            ```  
        """
        return self.__str__()

    # Helper method
    def print_ascii_tree(self:MCTS_Node) -> None:
        """
        Pretty-print the MCTS tree using the rich library.
        """
        def build_tree(node, label="root"):
            node_label = f"[green][Q={node.Q:.2f}, n={node.n}, id={node.id}][/green]"
            if label != "root":
                node_label = f"[red]({label})[/red] {node_label}"
            tree = Tree(node_label)
            for a in node.children.keys():
                child = node.children[a]
                if child is not None:
                    subtree = build_tree(child, label=a)
                    tree.add(subtree)
            return tree

        console = Console()
        tree = build_tree(self)
        console.rule("MCTS Tree")
        console.print(tree)
        console.rule()

    def make_decision(
            self:MCTS_Node, 
            beta:float=2.0
            ) -> int:
        """
        Use UCB (based on Q, n) to choose the action (see the comments for guidance).

        This method iterates over possible actions, checks if the corresponding child node 
        is either unexpanded or has not been visited, and immediately returns such an action 
        to encourage exploration. 
        Otherwise, it computes the UCB value for each action using the child's Q and n, 
        along with the exploration parameter `beta`. The action with the highest UCB value
        is selected, breaking ties randomly.

        Args:
            beta (float, optional): Exploration parameter controlling the trade-off between 
                                    exploration and exploitation. Default is 2.0.
        Returns:
            int: The selected action, either -1 or 1, based on the UCB criterion.

        """

        # Initialize a dict to hold UCB values for each action
        Qa = {}

        ### BEGIN SOLUTION

        for action, child in self.children.items():
            if child == None:
                chosen_a = action
                break
        else:
            for action, child in self.children.items():
                if child.n == 0:
                    chosen_a = action
                    break
                Qa[action] = child.Q /child.n + beta * np.sqrt(2 * np.log(self.n) / child.n)
            else:
                chosen_a = max(Qa, key=Qa.get)

        ### END SOLUTION

        assert chosen_a in [-1,1]
        return chosen_a

# create a fresh tree

def add_rollout(
        root: MCTS_Node, 
        env: IntegerDomainEnv, 
        max_env_steps: int
        ) -> bool:
    """
    Performs a single rollout (simulation) in a Monte Carlo Tree Search (MCTS) starting from the given root node.

    This function should perform the following steps:
    
    1. Tree Policy: Traverses the tree from the root node (using the env), selecting actions according to the node's `make_decision()` 
       function, until it reaches a leaf node (not yet expanded node) or a terminal state. Create a new leaf node for the chosen action 
       and append to the tree.
    
    2. Rollout Policy: From the leaf node, simulate the environment using a random policy until a terminal state is reached.

    3. Backup: Propagates the accumulated reward back up the tree, updating the statistics (Q,n) of each node 
       along the path.

    Note that an Exception is raised if the env is queried more than `max_env_steps` times. This aspect needs to be addressed in your code.
    You can check the current query count using `env.get_counter()`.

    Args:
        root (MCTS_Node): The root node of the current MCTS tree.
        env (Env): The environment in which the simulation is performed. Must support reset() and step(action) methods.
        max_env_steps (int): The maximum number of steps allowed in the environment.
    Returns:
        bool: True if the rollout completed successfully within the step limit, False if the step limit was exceeded.
    """


    # Initialization
    node = root
    env.reset()
    done = False
    R = 0

    max_exceeded = False

    ### BEGIN SOLUTION
    while not done and not max_exceeded:
        a = node.make_decision()
        (R, y, done) = env.step(a)
        max_exceeded = env.counter > max_env_steps
        if node.children[a] != None:
            node = node.children[a]
        else:
            node.children[a] = MCTS_Node(parent=node)
            node = node.children[a]
            break
    
    while not done and not max_exceeded:
        a = random_policy()
        (R, y, done) = env.step(a)
        max_exceeded = env.counter > max_env_steps
        
    while node is not None:
        node.Q += R
        node.n += 1
        node = node.parent

    return not max_exceeded

    ### END SOLUTION

if __name__ == "__main__":

    max_env_steps=1000
    w = -1
    l = 1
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
        
    # Visualize the tree
    root.print_ascii_tree()

    del env
    del node_0
    del root


