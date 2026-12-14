#include "grades/student.hpp"

namespace grades {

std::optional<Score> Score::from(int value) {
    if (value < 0 || value > 100)
        return std::nullopt;
    return Score{value};
}

int Score::value() const noexcept { return value_; }

bool Score::passed(int threshold) const noexcept {
    return value_ >= threshold;
}

Score::Score(int value) : value_{value} {}

} // namespace grades
