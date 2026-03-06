// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "@openzeppelin/contracts/utils/Base64.sol";

import "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";

contract VaultNFT is ERC721, ERC721URIStorage {
    using Strings for uint256;

    /// factory is allowed to call mint/update
    address public factory;

    uint256 private _nextTokenId;
    /// vault -> tokenId mapping (inverse kept in factory too)
    mapping(uint256 => address) public vaultOf;
    mapping(uint256 => address) public tokenOf;
    mapping(uint256 => uint256) public amountOf;

    constructor() ERC721("VaultNFT", "VNFT") {
        factory = msg.sender;
    }

    /// @notice mint a vault NFT to `to`, returns tokenId
    function mint(address to, address vault, address token, uint256 amount) external returns(uint256) {
        require(msg.sender == factory, "ONLY_FACTORY");
        _nextTokenId++;
        uint256 newItemId = _nextTokenId;
        vaultOf[newItemId] = vault;
        tokenOf[newItemId] = token;
        amountOf[newItemId] = amount;

        _safeMint(to, newItemId);
        _setTokenURI(newItemId, getTokenURI(newItemId));
        return newItemId;
    }

    /// @notice update stored amount after additional deposits
    function updateAmount(uint256 tokenId, uint256 amount) external {
        require(msg.sender == factory, "ONLY_FACTORY");
        amountOf[tokenId] = amount;
        _setTokenURI(tokenId, getTokenURI(tokenId));
    }

    // The following functions are overrides required by Solidity.

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }


function generateCharacter(uint256 tokenId) public view returns(string memory){
        address token = tokenOf[tokenId];
        uint256 amount = amountOf[tokenId];
        string memory symbol = IERC20Metadata(token).symbol();

        bytes memory svg = abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" preserveAspectRatio="xMinYMin meet" viewBox="0 0 350 350">',
            '<style>.base { fill: white; font-family: serif; font-size: 14px; }</style>',
            '<rect width="100%" height="100%" fill="black" />',
            '<text x="50%" y="30%" class="base" dominant-baseline="middle" text-anchor="middle">Vault NFT</text>',
            '<text x="50%" y="45%" class="base" dominant-baseline="middle" text-anchor="middle">Token: ', symbol, '</text>',
            '<text x="50%" y="60%" class="base" dominant-baseline="middle" text-anchor="middle">Amount: ', Strings.toString(amount), '</text>',
            '</svg>'
        );
        return string(
            abi.encodePacked(
                "data:image/svg+xml;base64,", 
                Base64.encode(svg)
            )
        );
    }

    function getTokenURI(uint256 tokenId) public view returns (string memory){
        bytes memory dataURI = abi.encodePacked(
            '{',
                '"name": "Vault NFT #', tokenId.toString(), '",',
                '"description": "This is my on-chain NFT",',
                '"image": "', generateCharacter(tokenId), '"',
            '}'
        );
        return string(
            abi.encodePacked(
                "data:application/json;base64,", 
                Base64.encode(dataURI)
            )
        );
    }

}
