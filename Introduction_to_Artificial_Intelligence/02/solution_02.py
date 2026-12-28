# If you are unfamiliar with PyTorch, we recommend you work through the 
# [PyTorch 60minutes Blitz](https://pytorch.org/tutorials/beginner/deep_learning_60min_blitz.html) first.
# 
# For the exercises below, no prior knowledge of PyTorch is assumed.
# 
# Visit [this link](https://pytorch.org/tutorials/index.html) for some PyTorch tutorials.
# 
# All functions where you need to write code are indicated by `##### This is an exercise #####` in the doctsring.

import os
import random
import numpy as np
import matplotlib.pyplot as plt
from matplotlib.colors import ListedColormap
from tqdm import trange
from typing import Tuple, List
from sklearn import datasets
from sklearn.model_selection import train_test_split

import torch
import torch.nn as nn
import torch.nn.functional as F
import torch.optim as optim
from torchsummary import summary

def get_device() -> torch.device:
    """
    Set the torch device.
    This function is already fully implemented.
    """
    device = torch.device('cpu')  # We don't need the GPU for these assignments
    return device

def set_seed(random_seed:int=1000) -> None:
    """
    Set the seed.
    This function is already fully implemented.
    """
    random.seed(random_seed)
    os.environ['PYTHONHASHSEED'] = str(random_seed)
    np.random.seed(random_seed)
    torch.manual_seed(random_seed)

def get_dataset(random_seed:int, n_samples:int) -> Tuple[np.ndarray, np.ndarray]:
    """
    Function to create a toy dataset for multiclass classification.
    Produces 3 classes arranged in concentric rings.

    This function is already fully implemented.
    """
    rng = np.random.RandomState(random_seed)

    # Split samples as evenly as possible across three classes.
    samples_per_class = [n_samples // 3, n_samples // 3, n_samples // 3]
    remainder = n_samples % 3
    for i in range(remainder):
        samples_per_class[i] += 1

    ring_radii = [2.0, 3.0, 4.0]
    ring_noise = 0.35

    xs = []
    ys = []
    for class_id, (count, base_radius) in enumerate(zip(samples_per_class, ring_radii)):
        theta = rng.uniform(0.0, 2.0 * np.pi, size=count)
        radius = rng.normal(loc=base_radius, scale=ring_noise, size=count)

        x = radius * np.cos(theta)
        y = radius * np.sin(theta)

        xs.append(np.column_stack((x, y)))
        ys.append(np.full(count, class_id, dtype=np.int64))

    X = np.vstack(xs)
    y = np.concatenate(ys)

    # Shuffle to avoid class ordering in contiguous blocks.
    permutation = rng.permutation(n_samples)
    X = X[permutation]
    y = y[permutation]

    return X, y

def plot_dataset():
    X, y = get_dataset(random_seed=42, n_samples=1500)
    plt.figure(figsize=(8, 6))
    plt.scatter(X[:, 0], X[:, 1], c=y, cmap='viridis', edgecolors='k', s=50)
    plt.xlabel(r'$x_0$', fontsize=12)
    plt.ylabel(r'$x_1$', fontsize=12)
    plt.title('Toy Dataset for Multiclass Classification (3 Classes)', fontsize=14)
    plt.savefig('dataset.pdf', bbox_inches='tight', dpi=150)


# Function for splitting into train and test sets
def split(dataset:Tuple[np.ndarray, np.ndarray], random_seed:int) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """
    Splits a dataset from sklearn into train and test sets.
    This function is already fully implemented.
    
    Args:
        dataset: sklearn dataset (data, labels) (2-tuple of numpy arrays)
    
    Returns: x_train, x_test, y_train, y_test (4-tuple of numpy arrays)
    """

    # Get data and labels
    X, Y = dataset

    # Reshape Y to [num_points, 1]
    Y = np.expand_dims(Y, axis=1)

    # Split the data into train and test sets
    X_train, X_test, Y_train, Y_test = train_test_split(X, Y, random_state=random_seed, train_size=0.75)
    
    print("Shape of data:")
    print(f"X_train: {X_train.shape}, X_test: {X_test.shape}, Y_train: {Y_train.shape}, Y_test: {Y_test.shape}")
    return X_train, X_test, Y_train, Y_test


def plot_decision_boundary(predict_fn, params, X_train, Y_train, X_test, Y_test, cmap='viridis'):
    """
    Plots the decision boundary predicted by the neural network for multiclass classification.
    
    This function creates a mesh grid, evaluates the model at each point,
    and displays the decision regions as a contourf plot with overlaid data points.
    """

    fig, ax = plt.subplots(1, 1, figsize=(10, 8))
    
    markers = ('s', '^', 'o')
    colors = ('red', 'blue', 'green')
    cmap = ListedColormap(colors[:len(np.unique(Y_train))])

    # For constructing the grid limits
    h = 0.02
    x_min, x_max = X_train[:, 0].min() - 10*h, X_train[:, 0].max() + 10*h
    y_min, y_max = X_train[:, 1].min() - 10*h, X_train[:, 1].max() + 10*h
    xx, yy = np.meshgrid(np.arange(x_min, x_max, h), np.arange(y_min, y_max, h))
    
    # Make predictions for each value inside the grid and reshape
    Z = predict_fn(params, np.c_[xx.ravel(), yy.ravel()])
    Z = Z.reshape(xx.shape)

    # Plot decision boundaries
    ax.contourf(xx, yy, Z, levels=np.arange(-0.5, len(np.unique(Y_train)) + 0.5, 1), 
                cmap=cmap, alpha=0.25)
    cs = ax.contour(xx, yy, Z, levels=np.arange(-0.5, len(np.unique(Y_train)) + 0.5, 1),
                    colors='k', alpha=0.5, linewidths=1.5)
    
    # Plot training data
    for idx, yv in enumerate(np.unique(Y_train[:, 0])): 
        ax.scatter(x=X_train[Y_train[:, 0] == yv, 0], 
                   y=X_train[Y_train[:, 0] == yv, 1], 
                   alpha=0.7, 
                   c=[cmap(idx)], 
                   marker=markers[idx], 
                   s=50,
                   label=f"Train class {int(yv)}",
                   edgecolors='k',
                   linewidth=1)

    # Plot test data
    for idx, yv in enumerate(np.unique(Y_test[:, 0])): 
        ax.scatter(x=X_test[Y_test[:, 0] == yv, 0], 
                   y=X_test[Y_test[:, 0] == yv, 1], 
                   alpha=0.5, 
                   c=[cmap(idx)], 
                   marker='x', 
                   s=100,
                   label=f"Test class {int(yv)}",
                   linewidth=2)
        
    ax.set_xlabel(r'$x_0$', fontsize=12)
    ax.set_ylabel(r'$x_1$', fontsize=12)
    ax.legend(ncol=2, fontsize=10)
    ax.set_title('Decision Boundary for Multiclass Classification (3 Classes)', fontsize=14)
    fig.savefig('decision_boundary.pdf', bbox_inches='tight', dpi=150)
    print("Decision boundary saved to decision_boundary.pdf")

def plot_loss(losses):
    """
    Plots the losses observed during training.
    This function is already fully implemented.
    """
    fig, ax = plt.subplots(1, 1)
    ax.plot(losses)
    ax.set_xlabel('Iterations')
    ax.set_ylabel('Loss')
    ax.set_title('Training Loss')
    fig.savefig('loss.pdf', bbox_inches='tight')
    print("Loss plot saved to loss.pdf")

class Network(nn.Module):
    def __init__(
            self, 
            input_size: int, 
            hidden_size: int,
            hidden_num: int, 
            output_size: int=3
            ) -> None:
        """
        ##### This is an exercise #####

        Ex. 2.1: Fill in the missing pieces in the initialization function.

        This function initializes the Network class by creating the network layers.

        Args:
            input_size (int): The size of the input layer.
            hidden_size (int): The size of each hidden layer.
            hidden_num (int): The number of hidden layers.
            output_size (int): The size of the output layer (number of classes = 3).
        """

        super(Network, self).__init__()

        self.hidden_size = hidden_size
        self.input_size = input_size
        self.hidden_num = hidden_num
        self.output_size = output_size
        
        # This is like a list that will hold the layers
        self.layers = nn.ModuleList()
        
        # Fill `self.layers` with Linear layers
        # The first layer and the output layers are shown
        # Fill in the remaining hidden layers
        # NOTE: There should not be any ReLUs here
        
        # Here is an example to help you:
        # If input_size=2, hidden_size=3, hidden_num=2, output_size=3
        # then self.layers should contain the following:
        # Linear(2, 3), Linear(3, 3), Linear(3, 3)

        self.layers.append(nn.Linear(input_size, hidden_size))
        
        ### BEGIN SOLUTION
        self.layers.extend([nn.Linear(hidden_size, hidden_size) for i in range(hidden_num - 1)])
        
        ### END SOLUTION
        
        self.layers.append(nn.Linear(hidden_size, output_size))

    def forward(
            self, 
            x: torch.tensor) -> torch.tensor:
        """
        ##### This is an exercise #####

        Ex. 2.2: Fill in the missing pieces in the forward function.

        This function defines the forward pass of the neural network
        by passing the input x through all the layers and returns 
        the prediction made by the network.

        Args:
            x (torch.tensor): Input tensor with shape (batch_size, ...)
        Returns:
            torch.tensor: Output tensor with shape (batch_size, num_classes).
        
        Steps:
            1. Flatten the input tensor `x` while keeping the batch dimension unchanged (done).
            2. Apply the ReLU activation function to the output of the first fully connected layer.
            3. Do this for each of the remaining hidden layers: apply the ReLU activation function to the output of the previous layer.
            4. Pass the output of the last hidden layer through the output layer without applying any activation function.
        Note:
            The final layer does not use an activation function, 
            which are used for tasks like classification where a subsequent softmax or other activation is applied.
        """        

        # Flatten the non-batch dimensions
        x = x.view(-1, self.input_size)  

        ### BEGIN SOLUTION
        for i in range(self.hidden_num - 1):
            x = F.relu(self.layers[i](x))
        x = self.layers[-1](x)

        ### END SOLUTION
        
        # Return x
        return x 
    

def get_network(            
        input_size: int, 
        hidden_size: int,
        hidden_num: int, 
        output_size: int
    ) -> Network:
    """
    A wrapper to get a new network.
    This function is already fully implemented.
    """
    return Network(input_size, hidden_size, hidden_num, output_size)

def predict(
        net: Network, 
        x: np.ndarray) -> np.ndarray:
    """
    ##### This is an exercise #####

    Ex 2.3: Implement the prediction function for multiclass classification.

    Function for producing network predictions. 
    This function takes the network (`net`) and the input data (`x`)
    and predicts the class labels (0, 1, or 2).
    To do so:
        1. First pass `x` through the network to get the output of shape (batch_size, 3)
        2. Apply `torch.argmax(...)` along dimension 1 to get the predicted class
        3. Return the predicted class labels as a numpy array
    """
    
    # During evaluation we make sure that gradients are turned off
    net.eval()
    
    # Make predictions (class 0, 1, or 2)
    
    predictions = None
    
    ### BEGIN SOLUTION
    output = net.forward(torch.from_numpy(x).float())
    predictions = torch.argmax(output,1).numpy()
    
    ### END SOLUTION

    return predictions

def calc_accuracy(Y_pred: np.ndarray, Y: np.ndarray) -> float:
    """
    ##### This is an exercise #####

    Ex. 2.4: Implement the accuracy function for multiclass classification

    Calculates the accuracy of the predictions against the true labels
    (What percent of the predicted labels Y_pred matches the true labels in Y)
    
    Args:
        Y_pred: Predictions of our model (numpy array of shape [m,] containing class indices 0, 1, or 2)
        Y: (numpy array of shape [m, 1])
        
    Returns: 
        accuracy (float between 0.0 and 1.0)
    
    """
    # Flatten Y to match Y_pred shape
    Y = Y.flatten()
    
    ### BEGIN SOLUTION
    p = np.sum((Y - Y_pred) == 0)
    accuracy = p/len(Y)

    ### END SOLUTION
    
    return accuracy

def train_network(
        net: Network, 
        inputs: np.ndarray, 
        labels: np.ndarray, 
        optimizer: torch.optim.SGD, 
        criterion: torch.nn.CrossEntropyLoss, 
        iterations: int = 10000
        ) -> Tuple[Network, List[float]]:
    """
    ##### This is an exercise #####

    Ex. 2.5: Implement the training function that takes an untrained network,
    the training inputs and labels, the optimizer, the loss criterion and 
    trains the network for a given number of iterations. Comments are provided
    to guide your implementation.

    Function for training the PyTorch network.
    
    Args:
        net: the neural network object
        inputs: numpy array of training data values
        labels: numpy array of training data labels (class indices 0, 1, 2)
        optimizer: PyTorch optimizer instance
        criterion: Instance of PyTorch CrossEntropyLoss
        iterations: number of training steps
    """
    
    # Before training, set the network to training mode
    net.train()

    # It is a common practice to track the losses during training
    # Here we just use a list, but there are much better ways of logging this
    # e.g. wandb, tensorboard, etc.
    # In each iteration during training, the numerical value of the loss
    # should be appended to this list.
    losses = list()

    # Here we use a tiny dataset. So we can loop over the entire dataset multiple times
    for _ in trange(iterations):  

        # Get the inputs; data is a list of [inputs, labels]
        # Convert to tensors if data is in the form of numpy arrays
        if not torch.is_tensor(inputs):
            inputs = torch.from_numpy(inputs.astype(np.float32)) 
            
        if not torch.is_tensor(labels):
            # For CrossEntropyLoss, labels should be LongTensor with shape (batch_size,)
            labels = torch.from_numpy(labels.astype(np.int64)).squeeze()

        # Follow these steps:
        # 1. Reset gradients: Zero the parameter gradients
        # 2. Forward: Pass `inputs` through the network to produce `outputs`
        # 3. Compute the loss: Use `criterion(...)` and pass it the `outputs` and `labels`
        # 4. Backward: Call the `backward` function in `loss`
        # 5. Store the loss for returning later: `losses.append(loss.item())`
        # 6. Update parameters: This is done using the optimizer's `step` function. 
        
        ### BEGIN SOLUTION
        optimizer.zero_grad()
        outputs = net.forward(inputs)
        loss = criterion(outputs, labels)
        loss.backward()
        losses.append(loss.item())
        optimizer.step()
        
        ### END SOLUTION 
        
    # Return the trained network and list of training losses
    return net, losses


def train_evaluate(
        lr: float, 
        input_size: int,
        hidden_size: int,
        hidden_num: int,
        output_size: int,
        train_x: np.ndarray,
        train_y: np.ndarray,
        test_x: np.ndarray,
        test_y: np.ndarray,
        max_iters: int,
        do_plots: bool = True,
    ):
    """
    This is the full training pipeline, where you do the following:
        1. Initialize the network
        2. Set the loss criterion
        3. Initialize the optimizer 
        4. Train the network
        5. Compute the training and testing accuracy
        6. Plot the losses and the decision boundary
    
    This function is already fully implemented.
    """

    # Initialize the network using INPUT_SIZE, HIDDEN_SIZE, HIDDEN_NUM and OUTPUT_SIZE
    net = get_network(
        input_size=input_size,
        hidden_size=hidden_size,
        hidden_num=hidden_num,
        output_size=output_size
    ).float()

    # View the layers and number of trainable parameters
    summary(net, input_size=(2,))

    # Define the loss criterion 
    # For multiclass classification (3 classes), use CrossEntropyLoss
    criterion = nn.CrossEntropyLoss()

    # Define the optimizer (use optim.SGD)
    optimizer = optim.SGD(
        net.parameters(), 
        lr=lr,
        momentum=0.9)

    # Train the network
    net, losses = train_network(
        net=net, 
        inputs=train_x, 
        labels=train_y, 
        optimizer=optimizer, 
        criterion=criterion, 
        iterations=max_iters
        )

    # Calculate the accuracies on the training and test data
    train_acc = calc_accuracy(
        predict(net, train_x), 
        train_y
        )

    test_acc = calc_accuracy(
        predict(net, test_x), 
        test_y
        )

    print(f"Train accuracy: {train_acc:.4f}, Test accuracy: {test_acc:.4f}")

    if do_plots:
        # Plot the loss function
        plot_loss(losses)

        # Plot the learned decision boundary
        plot_decision_boundary( 
            predict, 
            net, 
            train_x, 
            train_y, 
            test_x, 
            test_y)
    
    return train_acc, test_acc
    

if __name__ == '__main__':
    
    # DO NOT CHANGE!
    random_seed = 42 
    set_seed(random_seed=random_seed)

    # Get the dataset (now with 3 classes)
    blobs = get_dataset(
        random_seed=random_seed, 
        n_samples=1500
        )

    # Split the dataset into train and test sets
    blobs_x_train, blobs_x_test, blobs_y_train, blobs_y_test = split(
        dataset=blobs, 
        random_seed=100
        )

    # Define hyperparameters
    LEARNING_RATE = 0.01
    MAX_ITERATIONS = 1000
    INPUT_SIZE = 2
    HIDDEN_SIZE = 10
    HIDDEN_NUM = 2
    OUTPUT_SIZE = 3  # 3 classes

    # Train and evaluate
    train_acc, test_acc = train_evaluate(
        lr=LEARNING_RATE, 
        input_size=INPUT_SIZE,
        hidden_size=HIDDEN_SIZE,
        hidden_num=HIDDEN_NUM,
        output_size=OUTPUT_SIZE,
        train_x=blobs_x_train,
        train_y=blobs_y_train,
        test_x=blobs_x_test,
        test_y=blobs_y_test,
        max_iters=MAX_ITERATIONS,
    )
