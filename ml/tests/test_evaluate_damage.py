import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from evaluate_damage import pick_threshold  # noqa: E402


def test_pick_threshold_lowest_conf_reaching_target_precision():
    px = np.array([0.1, 0.3, 0.5, 0.7])
    p = np.array([[0.6, 0.8, 0.9, 0.95], [0.6, 0.8, 0.9, 0.95]])  # moyenne : 0.6, 0.8, 0.9, 0.95
    r = np.array([[0.9, 0.8, 0.7, 0.4], [0.9, 0.8, 0.7, 0.4]])
    assert pick_threshold(px, p, r) == (0.5, 0.9, 0.7)


def test_pick_threshold_falls_back_to_best_precision():
    px = np.array([0.1, 0.5])
    assert pick_threshold(px, np.array([[0.5, 0.7]]), np.array([[0.9, 0.6]])) == (0.5, 0.7, 0.6)
