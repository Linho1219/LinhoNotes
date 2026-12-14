#pragma once
#include <optional>
#include <string>

namespace grades {

class Score {
  public:
    [[nodiscard]] static std::optional<Score> from(int value);
    [[nodiscard]] int value() const noexcept;
    [[nodiscard]] bool passed(int threshold = 60) const noexcept;

  private:
    explicit Score(int value);
    int value_;
};

struct Student {
    int id{};
    std::string name;
    Score score;
};

} // namespace grades
