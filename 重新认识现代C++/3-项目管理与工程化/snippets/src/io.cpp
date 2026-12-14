#include "grades/io.hpp"

namespace grades {

std::optional<Student> read_student(std::istream &input) {
    int id{};
    std::string name;
    int raw_score{};

    if (!(input >> id >> name >> raw_score))
        return std::nullopt;

    const auto score = Score::from(raw_score);
    if (!score)
        return std::nullopt;

    return Student{id, std::move(name), *score};
}

void write_student(std::ostream &output, const Student &student) {
    output << student.id << ' ' << student.name << ' '
           << student.score.value() << '\n';
}

} // namespace grades
