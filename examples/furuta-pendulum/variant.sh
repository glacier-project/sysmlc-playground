# Sourced by the four Furuta scripts after choosing their default variant.
if [[ $# -gt 1 || ( $variant != deterministic && $variant != nondeterministic ) ]]; then
    echo "Usage: $0 [deterministic|nondeterministic]" >&2
    exit 2
fi

# Only the nondeterministic model embeds the Python physics.
if [[ $variant == deterministic ]]; then
    package=FurutaPendulumDeterministic
    python_args=(--python physics/furuta_physics.py)
else
    package=FurutaPendulum
    python_args=()
fi
