// SPDX-License-Identifier: MIT
//
// Thin C++20 harness for PIN-R4-net-node (shrincsnet/bitcoin-dev@d8b78453).
// Includes unmodified src/crypto/shrincs.cpp verbatim so both shrincs::Nibbles<32>
// (L158-166) and shrincs::wots_tw_pubkey_from_sig (L174-200, which inlines
// wots_tw_message_to_indexes at L177-188) are called directly without editing
// any pinned source file.
//
// Build (offline):
//   g++ -std=c++20 -O2 -Wall -Wextra -I<bitcoin-dev>/src -DDISABLE_OPTIMIZED_SHA256 \
//       harness_node.cpp <bitcoin-dev>/src/crypto/sha256.cpp -o harness_node
//
// Line protocol on stdin:
//   CTX <pk_seed_hex:32> <layer:u8> <tree_address:u64> <keypair_index:u32> <sig_hex:1120>
//   ROW <id> <message_hex:32>
//   CTRL_SIGBIT <id> <message_hex:32> <chain_idx:0..34>

#include <crypto/shrincs.cpp>

#include <array>
#include <cstdint>
#include <iostream>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

namespace {

int HexNibble(char c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

bool ParseHex(const std::string& hex, std::vector<unsigned char>& out)
{
    if (hex.size() % 2 != 0) return false;
    out.resize(hex.size() / 2);
    for (size_t i = 0; i < out.size(); ++i) {
        int hi = HexNibble(hex[2 * i]);
        int lo = HexNibble(hex[2 * i + 1]);
        if (hi < 0 || lo < 0) return false;
        out[i] = static_cast<unsigned char>((hi << 4) | lo);
    }
    return true;
}

std::string ToHex(std::span<const unsigned char> data)
{
    static constexpr char lut[] = "0123456789abcdef";
    std::string s;
    s.reserve(data.size() * 2);
    for (unsigned char b : data) {
        s.push_back(lut[b >> 4]);
        s.push_back(lut[b & 0x0f]);
    }
    return s;
}

} // namespace

int main()
{
    std::ios::sync_with_stdio(false);
    std::cin.tie(nullptr);

    std::unique_ptr<shrincs::Hasher> hasher;
    uint8_t layer{0};
    uint64_t tree_address{0};
    uint32_t keypair_index{0};
    std::vector<unsigned char> fixed_sig;

    std::string line;
    while (std::getline(std::cin, line)) {
        if (line.empty()) continue;
        std::istringstream iss(line);
        std::string cmd;
        if (!(iss >> cmd)) continue;

        if (cmd == "CTX") {
            std::string pk_seed_hex, sig_hex;
            unsigned layer_u{0};
            if (!(iss >> pk_seed_hex >> layer_u >> tree_address >> keypair_index >> sig_hex)) {
                std::cerr << "Malformed CTX\n";
                return 2;
            }
            std::vector<unsigned char> pk_seed;
            if (!ParseHex(pk_seed_hex, pk_seed) || pk_seed.size() != shrincs::N) {
                std::cerr << "Invalid pk_seed\n";
                return 2;
            }
            if (!ParseHex(sig_hex, fixed_sig) || fixed_sig.size() != shrincs::WOTS_TW_CHAINS_SIZE) {
                std::cerr << "Invalid fixed_sig\n";
                return 2;
            }
            layer = static_cast<uint8_t>(layer_u);
            hasher = std::make_unique<shrincs::Hasher>(pk_seed);
        } else if (cmd == "ROW") {
            if (!hasher) {
                std::cerr << "ROW before CTX\n";
                return 2;
            }
            std::string vid, msg_hex;
            if (!(iss >> vid >> msg_hex)) {
                std::cerr << "Malformed ROW\n";
                return 2;
            }
            std::vector<unsigned char> msg_vec;
            if (!ParseHex(msg_hex, msg_vec) || msg_vec.size() != shrincs::N) {
                std::cerr << "Invalid message\n";
                return 2;
            }
            shrincs::Node msg{};
            std::copy(msg_vec.begin(), msg_vec.end(), msg.begin());

            const auto msg_nibbles{shrincs::Nibbles<shrincs::WOTS_TW_CHAIN_COUNT1>(msg)};
            const auto pk{shrincs::wots_tw_pubkey_from_sig(
                *hasher, fixed_sig, msg, layer, tree_address, keypair_index)};

            std::cout << "{\"cmd\":\"ROW\",\"id\":\"" << vid << "\",\"msg_nibbles\":[";
            for (size_t i = 0; i < msg_nibbles.size(); ++i) {
                if (i > 0) std::cout << ',';
                std::cout << static_cast<unsigned>(msg_nibbles[i]);
            }
            std::cout << "],\"wots_pk\":\"" << ToHex(pk) << "\"}\n";
        } else if (cmd == "CTRL_SIGBIT") {
            if (!hasher) {
                std::cerr << "CTRL_SIGBIT before CTX\n";
                return 2;
            }
            std::string vid, msg_hex;
            unsigned chain_idx{0};
            if (!(iss >> vid >> msg_hex >> chain_idx) || chain_idx >= shrincs::WOTS_TW_CHAIN_COUNT) {
                std::cerr << "Malformed CTRL_SIGBIT\n";
                return 2;
            }
            std::vector<unsigned char> msg_vec;
            if (!ParseHex(msg_hex, msg_vec) || msg_vec.size() != shrincs::N) {
                std::cerr << "Invalid message\n";
                return 2;
            }
            shrincs::Node msg{};
            std::copy(msg_vec.begin(), msg_vec.end(), msg.begin());

            std::vector<unsigned char> mut_sig = fixed_sig;
            mut_sig[static_cast<size_t>(chain_idx) * shrincs::N] ^= 0x01U;
            const auto pk{shrincs::wots_tw_pubkey_from_sig(
                *hasher, mut_sig, msg, layer, tree_address, keypair_index)};
            std::cout << "{\"chain\":" << chain_idx
                      << ",\"cmd\":\"CTRL_SIGBIT\",\"id\":\"" << vid
                      << "\",\"wots_pk\":\"" << ToHex(pk) << "\"}\n";
        } else {
            std::cerr << "Unknown command: " << cmd << "\n";
            return 2;
        }
    }
    return 0;
}
