import numpy as np
import pytest
from typing import Tuple
from sklearn import datasets

import torch
import torch.nn as nn
import torch.optim as optim

from solution_02 import (
    get_device,
    set_seed,
    get_network,
    split,
    predict,
    calc_accuracy,
    train_network,
    get_dataset,
)


def get_dataset_multi_random(random_seed: int, n_samples: int) -> Tuple[np.ndarray, np.ndarray]:
    # Use the solution's generator for concentric rings
    return get_dataset(random_seed=random_seed, n_samples=n_samples)


@pytest.mark.parametrize(
    "input_size, hidden_size, hidden_num, output_size, layer_shapes",
    [
        (2, 20, 3, 3, [(2, 20), (20, 20), (20, 20), (20, 3)]),
    ],
)
def test_init(input_size, hidden_size, hidden_num, output_size, layer_shapes):
    random_seed = 42
    set_seed(random_seed=random_seed)
    torch.set_default_device(get_device())

    net = get_network(
        input_size=input_size,
        hidden_size=hidden_size,
        hidden_num=hidden_num,
        output_size=output_size,
    ).float()

    for l, shape in zip(net.layers, layer_shapes):
        assert isinstance(l, nn.Linear)
        assert l.in_features == shape[0]
        assert l.out_features == shape[1]


@pytest.mark.parametrize(
    "input_size, hidden_size, hidden_num, output_size, batch_size",
    [
        (2, 16, 3, 3, 32),
    ],
)
def test_forward(input_size, hidden_size, hidden_num, output_size, batch_size):
    random_seed = 42
    set_seed(random_seed=random_seed)
    torch.set_default_device(get_device())

    net = get_network(
        input_size=input_size,
        hidden_size=hidden_size,
        hidden_num=hidden_num,
        output_size=output_size,
    ).float()

    dummy_x = torch.rand(batch_size, input_size).float()
    dummy_out = net(dummy_x).detach()

    assert dummy_out.shape == (batch_size, output_size)


@pytest.mark.parametrize(
    "input_size, hidden_size, hidden_num, output_size, batch_size",
    [
        (2, 16, 3, 3, 20),
    ],
)
def test_predict(input_size, hidden_size, hidden_num, output_size, batch_size):
    random_seed = 42
    set_seed(random_seed=random_seed)
    torch.set_default_device(get_device())

    net = get_network(
        input_size=input_size,
        hidden_size=hidden_size,
        hidden_num=hidden_num,
        output_size=output_size,
    ).float()

    dummy_x_np = np.random.rand(batch_size, input_size)
    preds = predict(net=net, x=dummy_x_np)

    assert isinstance(preds, np.ndarray), "Prediction must be a numpy array"
    assert preds.shape == (batch_size,)
    # All predicted labels should be integers inside [0, output_size-1]
    assert np.all((preds >= 0) & (preds < output_size))


@pytest.mark.parametrize(
    "y_pred, y, req_accuracy",
    [
        (np.array([0, 1, 2]), np.array([[0], [1], [2]]), 1.0),
    ],
)
def test_calc_accuracy(y_pred, y, req_accuracy):
    accuracy = calc_accuracy(y_pred, y)
    assert 0.0 <= accuracy <= 1.0
    assert pytest.approx(accuracy, rel=1e-6) == req_accuracy


def test_train_network():
    random_seed = 42
    set_seed(random_seed=random_seed)
    torch.set_default_device(get_device())

    # Create a small multiclass concentric dataset
    X, y = get_dataset_multi_random(random_seed=random_seed, n_samples=300)

    x_train, x_test, y_train, y_test = split(dataset=(X, y), random_seed=random_seed)

    LEARNING_RATE = 0.01
    MAX_ITERATIONS = 3000

    net = get_network(
        input_size=2,
        hidden_size=16,
        hidden_num=3,
        output_size=3,
    ).float()

    criterion = nn.CrossEntropyLoss()
    optimizer = optim.SGD(net.parameters(), lr=LEARNING_RATE, momentum=0.9)

    net, losses = train_network(
        net=net,
        inputs=x_train,
        labels=y_train,
        optimizer=optimizer,
        criterion=criterion,
        iterations=MAX_ITERATIONS,
    )

    assert losses[0] > losses[-1], "Final loss should be smaller than initial loss"

    train_acc = calc_accuracy(predict(net, x_train), y_train)
    test_acc = calc_accuracy(predict(net, x_test), y_test)

    assert 0.5 < train_acc <= 1.0, f"Train accuracy is {train_acc:.2f} but should be > 0.5"
    assert 0.5 < test_acc <= 1.0, f"Test accuracy is {test_acc:.2f} but should be > 0.5"
