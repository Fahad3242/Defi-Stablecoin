// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title DecentralizeStablecoin
 * @dev A simple stablecoin implementation with basic ERC20 functionality
 * @notice This is a basic implementation for educational purposes
 */
contract DecentralizeStablecoin {
    // State variables
    string public name;
    string public symbol;
    uint8 public decimals;
    uint256 public totalSupply;
    
    address public owner;
    
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    
    // Events
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event Mint(address indexed to, uint256 value);
    event Burn(address indexed from, uint256 value);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    modifier validAddress(address _address) {
        require(_address != address(0), "Invalid address");
        _;
    }
    
    // Constructor
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals,
        uint256 _initialSupply
    ) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        owner = msg.sender;
        totalSupply = _initialSupply * 10**_decimals;
        balanceOf[msg.sender] = totalSupply;
        
        emit Transfer(address(0), msg.sender, totalSupply);
    }
    
    // ERC20 Functions
    
    /**
     * @dev Transfer tokens to a specified address
     * @param _to The address to transfer to
     * @param _value The amount to be transferred
     * @return success Whether the transfer was successful
     */
    function transfer(address _to, uint256 _value) 
        public 
        validAddress(_to) 
        returns (bool success) 
    {
        require(balanceOf[msg.sender] >= _value, "Insufficient balance");
        require(_to != address(0), "Cannot transfer to zero address");
        
        balanceOf[msg.sender] -= _value;
        balanceOf[_to] += _value;
        
        emit Transfer(msg.sender, _to, _value);
        return true;
    }
    
    /**
     * @dev Transfer tokens from one address to another
     * @param _from The address to transfer from
     * @param _to The address to transfer to
     * @param _value The amount to be transferred
     * @return success Whether the transfer was successful
     */
    function transferFrom(address _from, address _to, uint256 _value) 
        public 
        validAddress(_to) 
        returns (bool success) 
    {
        require(balanceOf[_from] >= _value, "Insufficient balance");
        require(allowance[_from][msg.sender] >= _value, "Insufficient allowance");
        require(_to != address(0), "Cannot transfer to zero address");
        
        balanceOf[_from] -= _value;
        balanceOf[_to] += _value;
        allowance[_from][msg.sender] -= _value;
        
        emit Transfer(_from, _to, _value);
        return true;
    }
    
    /**
     * @dev Approve the passed address to spend the specified amount of tokens
     * @param _spender The address which will spend the funds
     * @param _value The amount of tokens to be spent
     * @return success Whether the approval was successful
     */
    function approve(address _spender, uint256 _value) 
        public 
        validAddress(_spender) 
        returns (bool success) 
    {
        allowance[msg.sender][_spender] = _value;
        emit Approval(msg.sender, _spender, _value);
        return true;
    }
    
    // Stablecoin-specific Functions
    
    /**
     * @dev Mint new tokens (only owner)
     * @param _to The address to mint tokens to
     * @param _value The amount of tokens to mint
     */
    function mint(address _to, uint256 _value) 
        public 
        onlyOwner 
        validAddress(_to) 
    {
        totalSupply += _value;
        balanceOf[_to] += _value;
        
        emit Mint(_to, _value);
        emit Transfer(address(0), _to, _value);
    }
    
    /**
     * @dev Burn tokens from caller's balance
     * @param _value The amount of tokens to burn
     */
    function burn(uint256 _value) public {
        require(balanceOf[msg.sender] >= _value, "Insufficient balance to burn");
        
        balanceOf[msg.sender] -= _value;
        totalSupply -= _value;
        
        emit Burn(msg.sender, _value);
        emit Transfer(msg.sender, address(0), _value);
    }
    
    /**
     * @dev Burn tokens from a specific address (only owner)
     * @param _from The address to burn tokens from
     * @param _value The amount of tokens to burn
     */
    function burnFrom(address _from, uint256 _value) 
        public 
        onlyOwner 
        validAddress(_from) 
    {
        require(balanceOf[_from] >= _value, "Insufficient balance to burn");
        
        balanceOf[_from] -= _value;
        totalSupply -= _value;
        
        emit Burn(_from, _value);
        emit Transfer(_from, address(0), _value);
    }
    
    // View Functions
    
    /**
     * @dev Get the total supply of tokens
     * @return The total supply
     */
    function getTotalSupply() public view returns (uint256) {
        return totalSupply;
    }
    
    /**
     * @dev Get the balance of a specific address
     * @param _address The address to check
     * @return The balance of the address
     */
    function getBalance(address _address) public view returns (uint256) {
        return balanceOf[_address];
    }
    
    /**
     * @dev Get the allowance between two addresses
     * @param _owner The owner address
     * @param _spender The spender address
     * @return The allowance amount
     */
    function getAllowance(address _owner, address _spender) 
        public 
        view 
        returns (uint256) 
    {
        return allowance[_owner][_spender];
    }
}
