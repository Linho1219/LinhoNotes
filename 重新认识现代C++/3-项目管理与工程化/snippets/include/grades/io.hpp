#pragma once
#include "student.hpp"
#include <iostream>
#include <optional>

namespace grades {

std::optional<Student> read_student(std::istream &input);

void write_student(std::ostream &output, const Student &student);

} // namespace grades
