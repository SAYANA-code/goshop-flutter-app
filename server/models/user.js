const mongoose = require("mongoose");
const { productSchema } = require("./product");

const userSchema = mongoose.Schema({
    name: {
        required: true,
        type: String,
        trim: true,
         validate: {
            validator: (value) => {
                
                return (value.length != null)
            },
            message: "Please enter a valid name"
        }
         

    },
    email: {
        required: true,
        type: String,
        trim: true,
        validate: {
            validator: (value) => {
                const regex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                return value.match(regex);
            },
            message: "Please enter a valid email address"
        }
    },
    password: {
        required: true,
        type: String,
        validate: {
            validator: (value) => {
                return value.length > 6;
            },
            message: "Please enter a long password"
        } 
    },
    address: {
        type: String,
        default: ''
    },
    type: {
        type: String,
        default: 'user'
    },
    cart: [
        {
            product: productSchema,
            quantity: {
                type: Number,
                required: true
            }
        }
    ]
});

const User = mongoose.model('User', userSchema);

module.exports = User;