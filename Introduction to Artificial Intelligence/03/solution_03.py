import numpy as np
import matplotlib.pyplot as plt
from tqdm import trange
from typing import Tuple, List
import torch
import torch.nn as nn
import torch.optim as optim

from utils import set_seed, get_dataset, Network, get_network, get_true_y

def ucb_discrete(
        env_step: callable, 
        K: int, 
        n: int
    ) -> int:
    """
    UCB for standard Bandits (discrete actions). 
    See Q.1. in the readme for details about this task.
    """

    beta = 2.0  ## DO NOT CHANGE

    actions = np.arange(K)
    acc_returns = np.zeros(actions.shape)
    n_samples = np.zeros(actions.shape)

    best_action = None

    ### BEGIN SOLUTION
    # Playing every machine once
    acc_returns += np.array([env_step(a) for a in actions])
    n_samples += 1

    for i in range(K, n):
        mu = acc_returns / n_samples
        #i = K + i  # number of times that machines have been played starts at K after playing each machine once
        UCB1_crit = mu + beta * np.sqrt(2 * np.log(i)/ n_samples)
        a = np.argmax(UCB1_crit)
        r = env_step(a)
        acc_returns[a] += r
        n_samples[a] += 1
    
    best_action = np.argmax(acc_returns/n_samples)

    ### END SOLUTION

    return best_action

def predict(
        net: Network, 
        a: np.ndarray,
        eval:bool=False) -> torch.tensor:
    """
    Prediction function for regression with a neural network.
    See Q.2(a) in the readme for details about this task.

    Function for producing network predictions.
    This function takes the network (`net`) and the input data (`x`)
    and predicts the regression output. The output should be a real number between 0 and 1.
    """

    # Set to eval mode if not used during training
    if eval:
        net.eval()
        
    predictions = None
    
    if not torch.is_tensor(a):
        a = torch.from_numpy(a.astype(np.float32))

    ### BEGIN SOLUTION
    #a = torch.from_numpy(a).float()
    predictions = torch.sigmoid(net.forward(a))

    ### END SOLUTION

    return predictions


def regression(
        dataset: Tuple[np.ndarray, np.ndarray],
        hidden_size:int, 
        hidden_num:int, 
        iterations:int,
        learning_rate:float,
    ) -> Tuple[Network, List[float]]:

    """
    Training logic for regression with a neural network.
    See Q.2(a) in the readme for details about this task.
    """

    # Get the inputs; data is a tuple of [x, y]
    a, r = dataset

    # Convert to tensors if data is in the form of numpy arrays
    if not torch.is_tensor(a):
        a_torch = torch.from_numpy(a.astype(np.float32)) 
        
    if not torch.is_tensor(r):
        r_torch = torch.from_numpy(r.astype(np.float32))

    # The input and output sizes are needed to create the network
    input_size = a.shape[1]
    output_size = r.shape[1]

    # Initialize the network
    net = get_network(
        input_size=input_size,
        hidden_size=hidden_size,
        hidden_num=hidden_num,
        output_size=output_size
    )

    # List to track losses
    losses = list()

    ### BEGIN SOLUTION
    criterion = torch.nn.MSELoss()
    optimizer = torch.optim.SGD(net.parameters(), lr=learning_rate, momentum=0.9)
    
    for _ in trange(iterations):
        optimizer.zero_grad()
        outputs = predict(net, a_torch)
        loss = criterion(outputs, r_torch)
        loss.backward()
        losses.append(loss.item())
        optimizer.step()

    ### END SOLUTION
            
    return net, losses


def resample_with_replacement(
        dataset: Tuple[np.ndarray, np.ndarray]
    ) -> Tuple[np.ndarray, np.ndarray]:
    """
    Resampling with replacement for bootstrapping.
    See Q.2(b) in the readme for details about this task.
    """
    
    a, r = dataset
    assert a.shape[0] == r.shape[0]

    n_sample = a.shape[0]

    a_resampled, r_resampled = None, None
    
    ### BEGIN SOLUTION
    idx_resampled = np.random.choice(n_sample, size=n_sample)
    a_resampled = a[idx_resampled]
    r_resampled = r[idx_resampled]

    ### END SOLUTION

    return a_resampled, r_resampled

def bootstrap(
        k:int,
        dataset: Tuple[np.ndarray, np.ndarray],
    ) -> List[Network]:
    """
    Logic for bootstrapping.
    See Q.2(b) in the readme for details about this task.
    """

    nets = list()

    ### BEGIN SOLUTION
    for j in range(k):
        D_j = resample_with_replacement(dataset)
        #net, _ = regression(D_j, D_j[0].size * 4, 3, 200, 0.1)
        net, _ = regression(D_j, 30, 2, 2000, 0.1)
        nets.append(net)

    ### END SOLUTION

    return nets

def ucb_continuous(a:np.ndarray, 
                   nets: List[Network],
                   beta:float=1.0
    ) -> float:
    """
    Logic for selecting continuous actions with UCB.
    See Q.2(c) in the readme for details about this task.
    """
    best_action = None

    k = len(nets)
    n = a.shape[0]

    # Used for storing the prediction for each action (in columns) and k (in rows)
    r_hats = np.zeros(shape=(k, n))

    # Mean and std (these need to be computed for selecting the best action)
    r_hat_mean = None
    r_hat_std = None

    ### BEGIN SOLUTION
    for j in range(n):
        for i in range(k):
            r_hats[i][j] = predict(nets[i], a[j]).item()
    
    r_hat_mean = np.mean(r_hats, axis=0)
    r_hat_std = np.std(r_hats, axis=0)

    best_action = a[np.argmax(r_hat_mean + beta * r_hat_std), 0]

    ### END SOLUTION

    assert isinstance(best_action, float)
    assert r_hat_mean.shape == r_hat_std.shape == a.flatten().shape

    return best_action

def create_plots(n_samples=50, k=10, seed=100):
    """
    Plotting code (already implemented)
    """

    set_seed(seed)
    dataset = a,r = get_dataset(n_samples)
    nets = bootstrap(k=k, dataset=dataset) 

    ### BEGIN SOLUTION
    a_dense = np.linspace(-1.0, 1.0, 1000).reshape(-1, 1)

    r_hats = np.array([[predict(net, action).item() for action in a_dense] for net in nets])
    r_hat_mean = np.mean(r_hats, axis=0)
    r_hat_std = np.std(r_hats, axis=0)

    a = a.flatten()
    r = r.flatten()
    a_dense = a_dense.flatten()
    r_true = get_true_y(a_dense)

    plt.plot(a_dense, r_true, label='true', linewidth=2, color='red')
    plt.plot(a_dense, r_hat_mean, label='mean', linewidth=2, color='blue')
    plt.fill_between(a_dense, r_hat_mean - r_hat_std, r_hat_mean + r_hat_std, alpha=0.3, label='std')
    plt.scatter(a, r, s=20, alpha=0.8, edgecolors='none', label='training data', color="black")
    plt.xlabel('a')
    plt.ylabel('r')
    plt.title(f"Bootstrapping with k={k}, n={n_samples}")
    plt.legend()
    plt.grid(True, alpha=0.6)
    plt.show()
    ### END SOLUTION

if __name__ == "__main__":
    create_plots(n_samples=50, k=10, seed=100)