#include "grades/io.hpp"
#include "grades/student.hpp"
#include <cstddef>
#include <iostream>
#include <optional>
#include <ranges>
#include <string>
#include <utility>
#include <vector>

int main() {
    int count{};
    std::cout << "Number of students: ";
    if (!(std::cin >> count) || count < 0) {
        std::cerr << "Invalid student count\n";
        return 1;
    }

    std::vector<grades::Student> students;
    students.reserve(static_cast<std::size_t>(count));

    std::cout << "Enter id, name and score for each student:\n";
    for (int index{}; index < count; ++index) {
        auto student = grades::read_student(std::cin);
        if (!student) {
            std::cerr << "Invalid student data\n";
            return 1;
        }
        students.push_back(std::move(*student));
    }

    auto failed_students =
        students | std::views::filter([](const grades::Student &student) {
            return !student.score.passed();
        });

    std::cout << "Students who failed:\n";
    for (const grades::Student &student : failed_students) {
        grades::write_student(std::cout, student);
    }
}
