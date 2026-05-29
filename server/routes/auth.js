const express = require('express');
const User = require('../models/user');
const bcryptjs = require('bcryptjs');
const jwt = require('jsonwebtoken');
const auth = require('../middlewares/auth');

const authRouter = express.Router();

authRouter.post('/api/signup', async (req, res) => {

    try {
        const { name, email, password } = req.body;

    const existingUser = await User.findOne({ email });

    if(existingUser) {
        return res.status(400).json({ msg: "User with same email already exists!"}); 
    }

    const hashedPassword = await bcryptjs.hash(password, 8);

    let user = new User({
        email,
        password: hashedPassword,
        name
    });
    user = await user.save();
    res.json({user});
    } catch(e){
        res.status(500).json({error: e.message});
    }
    
});


authRouter.post('/api/signin', async (req, res) => {


    try {
        const {email, password } = req.body;

    const existingUser = await User.findOne({ email });

    if(!existingUser) {
        return res.status(400).json({ msg: "User with this email does not exist!"}); 
    }

    const isMatch = await bcryptjs.compare(password, existingUser.password);

    if(!isMatch){
        return res.status(400).json({ msg: "Incorrect Password."});
    }

    const token = jwt.sign({id: existingUser._id}, "passwordKey");
    res.json({token, ...existingUser._doc});
    } catch(e){
        res.status(500).json({error: e.message});
    }
      
})

authRouter.post("/api/tokenIsValid", async (req, res) => {
    try {
        const token = req.header('x-auth-token');
        if(!token) return res.json(false);
        const verified = jwt.verify(token, "passwordKey");
        if(!verified) return res.json(false);

        const user = await User.findById(verified.id);
        if(!user) return res.json(false);
        return res.json(true);
    } catch (e) {
        res.json(false);
    }
})

authRouter.get("/api/", auth, async (req, res) => {
   try {
    const user = await User.findById(req.user);
    if(!user) {
        return res.status(404).json({error: "User not found", token: ''});
    }
    res.json({...user._doc, token: req.token});
   } catch(e) {
    res.status(500).json({error: e.message, token: ''});
   }
})


module.exports = authRouter;