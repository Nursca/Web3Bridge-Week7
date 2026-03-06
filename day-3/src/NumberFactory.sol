// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

contract NumberFactory {
    event YYY(address);

    function registerNumber(uint256 _no) external {

        // deploy clone
        bytes32 salt = bytes32(_no);
        NumberChildrenInlineAssembly n = new NumberChildrenInlineAssembly{salt: salt}(_no);

        emit YYY(address(n));

    }
}

// contract NumberChildren {
//     uint256 ownerNumber;

//     constructor(uint256 _no) {
//         ownerNumber = _no;
//     }

//     function checkHash() public view returns(bytes32 r) {
//         r = keccak256(abi.encodePacked(ownerNumber));
//     }


// }

contract NumberChildrenInlineAssembly {
    uint256 ownerNumber;

    constructor(uint256 _no) {
        ownerNumber = _no;
    }

    function checkHash() public view returns (bytes memory r) {
        assembly {
            let code := mload(0x40)
            mstore(code, sload(ownerNumber.slot))
            r := keccak256(code, 32)
        }
    }
}