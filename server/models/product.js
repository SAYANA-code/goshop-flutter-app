const mongoose = require("mongoose");
const ratingSchema = require("./rating");

const productSchema = mongoose.Schema({
    name: {
        required: true,
        type: String,
        trim: true,
    },
    description: {
        required: true,
        type: String,
        trim: true,
    },
    images: [
        {
            type: String,
            required: true
        }
    ],
    quantity: {
        type: Number,
        validate: {
            validator: (v) => v !== null && v !== undefined,
            message: 'quantity is required'
        }
    },
    price: {
        type: Number,
        validate: {
            validator: (v) => v !== null && v !== undefined,
            message: 'price is required'
        }
    },
    number: {
        type: Number,
        validate: {
            validator: (v) => v !== null && v !== undefined,
            message: 'number is required'
        }
    },
    category: {
        required: true,
        type: String
    },

    ratings: [ratingSchema]
});

const Product = mongoose.model('Product', productSchema);

module.exports = {Product, productSchema};