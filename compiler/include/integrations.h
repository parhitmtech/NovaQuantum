#ifndef NOVA_INTEGRATIONS_H
#define NOVA_INTEGRATIONS_H
// The external service used by `orbit hf` programs.

#include <string>

// src/integrations/hf.cc — HuggingFace Inference API.
std::string hf_escape_json(const std::string& s);
std::string hf_extract_text(const std::string& json);

#endif
