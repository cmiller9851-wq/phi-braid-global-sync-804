// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
/// @title EscrowWith804 - immutable beneficiary + proof hash; one-shot explicit-amount release.
contract EscrowWith804 {
    address public immutable owner; address public immutable multisig;
    address public immutable beneficiary; bytes32 public immutable proofHash;
    bool public sync804; bool public released; uint256 private _lock;
    event Sync804Set(bool indexed value,address indexed caller);
    event Released(address indexed recipient,uint256 amount);
    modifier onlyOwner(){ require(msg.sender==owner,"owner only"); _; }
    modifier onlyMultisig(){ require(msg.sender==multisig,"multisig only"); _; }
    modifier nonReentrant(){ require(_lock==0,"reentrant"); _lock=1; _; _lock=0; }
    constructor(address _owner,address _multisig,address _beneficiary,bytes32 _proofHash){
        require(_owner!=address(0),"owner zero"); require(_multisig!=address(0),"multisig zero");
        require(_beneficiary!=address(0),"beneficiary zero"); require(_proofHash!=bytes32(0),"proof zero");
        owner=_owner; multisig=_multisig; beneficiary=_beneficiary; proofHash=_proofHash;
    }
    function setSync804(bool v,bytes32 proof) external onlyMultisig {
        if(v) require(proof==proofHash,"proof mismatch");
        sync804=v; emit Sync804Set(v,msg.sender);
    }
    function release(uint256 amount) external onlyOwner nonReentrant {
        require(sync804,"PHI-BRAID #804 not satisfied");
        require(!released,"already released");
        require(amount>0 && amount<=address(this).balance,"bad amount");
        released=true; sync804=false;
        (bool ok,)=beneficiary.call{value:amount}(""); require(ok,"transfer failed");
        emit Released(beneficiary,amount);
    }
    receive() external payable {}
}
