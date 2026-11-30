"""Is the share of buyers different between devices?

Input: the result of sql/11_users_by_device.sql (one row per user).
Run: python3 analysis/device_test.py (standard library only)
"""
from math import erfc, exp, sqrt

# device: (users, buyers)
DATA = {
    "desktop": (156905, 2518),
    "mobile": (107175, 1802),
    "tablet": (6074, 99),
}


def two_proportion_test(a, b):
    """Two-sided z-test and 95% confidence interval for the difference b - a."""
    (n1, k1), (n2, k2) = a, b
    p1, p2 = k1 / n1, k2 / n2
    pooled = (k1 + k2) / (n1 + n2)
    z = (p2 - p1) / sqrt(pooled * (1 - pooled) * (1 / n1 + 1 / n2))
    p_value = erfc(abs(z) / sqrt(2))
    margin = 1.96 * sqrt(p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2)
    return p2 - p1, z, p_value, (p2 - p1 - margin, p2 - p1 + margin)


def chi_square_three_groups(data):
    """Chi-square test of a 3 x 2 table (2 degrees of freedom)."""
    assert len(data) == 3, "the p-value formula below holds only for 3 groups"
    rate = sum(k for _, k in data.values()) / sum(n for n, _ in data.values())
    chi2 = sum(
        (k - n * rate) ** 2 / (n * rate) + (k - n * rate) ** 2 / (n * (1 - rate))
        for n, k in data.values()
    )
    return chi2, exp(-chi2 / 2)


if __name__ == "__main__":
    diff, z, p_value, (low, high) = two_proportion_test(DATA["desktop"], DATA["mobile"])
    print("Mobile vs desktop")
    print(f"  difference: {100 * diff:.2f} percentage points")
    print(f"  z = {z:.2f}, p = {p_value:.3f}")
    print(f"  95% CI: {100 * low:.2f} to {100 * high:.2f} percentage points")
    chi2, p_all = chi_square_three_groups(DATA)
    print("All three devices")
    print(f"  chi-square = {chi2:.2f}, p = {p_all:.3f}")
