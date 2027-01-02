// Interpreter: HuggingFace inference. Split out of execute_program (interpreter.cc).
#include <iostream>
#include <cstdio>
#include <cstdlib>
#include <cstdarg>
#include <cctype>
#include <cstring>
#include <string>
#include <stack>
#include <chrono>
#include <map>
#include <set>
#include <vector>
#include <algorithm>
#include <fstream>
#include <sstream>
#include <cmath>
#include <random>
#include <unordered_map>
#include <unordered_set>
#ifndef _WIN32
#include <unistd.h>
#endif
#include "lexer.h"
#include "compiler.h"
#include "autograd.h"
#include "optimizer.h"
#include "regalloc.h"
#include "integrations.h"
#include "runtime.h"
#include "tensor_ops.h"
#include "interp_internal.h"

using namespace std;

InstructionNode* exec_hf_infer(InstructionNode* pc)
{
    do {
            auto& hf = pc->hf_inst;
            string model = strMem[mem[hf.model_slot]];

            if (hf.op == HF_OP_SET_TOKEN) {
                hf_api_token = model;
                pc = pc->next;
                break;
            }

            if (hf.op == HF_OP_DATASET) {
                // model_slot holds dataset name, input_slot holds split string
                string dsName  = model;
                string dsSplit = (hf.input_slot >= 0) ? strMem[mem[hf.input_slot]] : "train";
                string handle  = dsName + ":" + dsSplit;
                int strIdx = (int)strMem.size();
                strMem.push_back(handle);
                if (hf.result_slot >= 0) mem[hf.result_slot] = strIdx;
                pc = pc->next;
                break;
            }

            // Trim any whitespace/newlines the parser may have left in the model name
            while (!model.empty() && (model.back() == ' ' || model.back() == '\n' ||
                   model.back() == '\r' || model.back() == '\t')) model.pop_back();
            while (!model.empty() && (model.front() == ' ' || model.front() == '\n' ||
                   model.front() == '\r' || model.front() == '\t')) model = model.substr(1);

            string tok = hf_api_token;
            if (tok.empty()) {
                const char* env = getenv("HF_API_TOKEN");
                if (env) tok = env;
            }
            // Trim token too
            while (!tok.empty() && (tok.back() == ' ' || tok.back() == '\n' ||
                   tok.back() == '\r' || tok.back() == '\t')) tok.pop_back();

            string input = (hf.input_slot >= 0) ? strMem[mem[hf.input_slot]] : "";

            string payload;
            if (hf.op == HF_OP_GENERATE) {
                payload = "{\"inputs\":\"" + hf_escape_json(input) +
                          "\",\"parameters\":{\"max_new_tokens\":" +
                          to_string(hf.max_tokens) + "}}";
            } else {
                payload = "{\"inputs\":\"" + hf_escape_json(input) + "\"}";
            }

            string jobTag      = to_string((long long)(intptr_t)pc);
            string payloadFile = "/tmp/hf_payload_" + jobTag + ".json";
            string tmpOut      = "/tmp/hf_resp_"    + jobTag + ".json";
            string pyFile      = "/tmp/hf_req_"     + jobTag + ".py";

            // Write the JSON payload to a file — avoids all shell-quoting issues.
            { ofstream pf(payloadFile); pf << payload; }

            // Use Python urllib with:
            //   ProxyHandler({})  — disables all env-based proxies
            //   NoRedirect        — catches HTTP redirects before they reach HTML pages.
            //                       HF redirects requests with invalid/missing tokens
            //                       to huggingface.co (HTML) instead of returning JSON.
            string pyScript =
                "import urllib.request, urllib.error, json, sys\n"
                "\n"
                "class NoRedirect(urllib.request.HTTPRedirectHandler):\n"
                "    def redirect_request(self, req, fp, code, msg, headers, newurl):\n"
                "        raise Exception('HF API redirected ' + str(code) + ' to: ' + newurl[:80]\n"
                "                        + ' — check your HF token is valid')\n"
                "\n"
                "with open('" + payloadFile + "', 'rb') as f: data = f.read()\n"
                "url = 'https://api-inference.huggingface.co/models/" + model + "'\n"
                "req = urllib.request.Request(url, data=data, method='POST')\n"
                "req.add_header('Authorization', 'Bearer " + tok + "')\n"
                "req.add_header('Content-Type', 'application/json')\n"
                "opener = urllib.request.build_opener(urllib.request.ProxyHandler({}), NoRedirect)\n"
                "try:\n"
                "    with opener.open(req, timeout=30) as r:\n"
                "        sys.stdout.write(r.read().decode('utf-8'))\n"
                "except urllib.error.HTTPError as e:\n"
                "    try: sys.stdout.write(e.read().decode('utf-8'))\n"
                "    except: sys.stdout.write(json.dumps({'error': 'HTTP ' + str(e.code)}))\n"
                "except Exception as e:\n"
                "    sys.stdout.write(json.dumps({'error': str(e)}))\n";

            { ofstream pf(pyFile); pf << pyScript; }

            string pyCmd = "python3 " + pyFile + " > " + tmpOut + " 2>/dev/null";
            fprintf(stderr, "HF_CMD: python3 %s\n", pyFile.c_str());
            if (system(pyCmd.c_str()) == -1)
                fprintf(stderr, "hf: could not start python3\n");

            string response;
            {
                ifstream rf(tmpOut);
                response.assign(istreambuf_iterator<char>(rf),
                                istreambuf_iterator<char>());
            }
            fprintf(stderr, "HF_RESP: %s\n", response.substr(0, 200).c_str());
            remove(payloadFile.c_str());
            remove(pyFile.c_str());
            remove(tmpOut.c_str());

            if (hf.result_slot >= 0) {
                string text = hf_extract_text(response);
                int strIdx = (int)strMem.size();
                strMem.push_back(text);
                mem[hf.result_slot] = strIdx;
            }

            pc = pc->next;
            break;
    } while (0);
    return pc;
}
